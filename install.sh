#!/bin/bash

# ============================================
#  repeat-me — Universal Linux WiFi Repeater
#  https://github.com/Danieldlr13/repeat-me
# ============================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "  ██████╗ ███████╗██████╗ ███████╗ █████╗ ████████╗    ███╗   ███╗███████╗"
echo "  ██╔══██╗██╔════╝██╔══██╗██╔════╝██╔══██╗╚══██╔══╝    ████╗ ████║██╔════╝"
echo "  ██████╔╝█████╗  ██████╔╝█████╗  ███████║   ██║       ██╔████╔██║█████╗  "
echo "  ██╔══██╗██╔══╝  ██╔═══╝ ██╔══╝  ██╔══██║   ██║       ██║╚██╔╝██║██╔══╝  "
echo "  ██║  ██║███████╗██║     ███████╗██║  ██║   ██║       ██║ ╚═╝ ██║███████╗"
echo "  ╚═╝  ╚═╝╚══════╝╚═╝     ╚══════╝╚═╝  ╚═╝   ╚═╝       ╚═╝     ╚═╝╚══════╝"
echo -e "${NC}"
echo -e "${GREEN}  Universal Linux WiFi Repeater${NC}"
echo ""

# Check root
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}❌ Run as root: sudo bash install.sh${NC}"
  exit 1
fi

# ── Language selection ──────────────────────
echo -e "${BLUE}🌍 Select language / Selecciona idioma:${NC}"
echo "  [1] English"
echo "  [2] Español"
read -p "  > " LANG_OPT
LANG_OPT=${LANG_OPT:-1}

if [ "$LANG_OPT" = "2" ]; then
  MSG_PKG="📦 Instalando hostapd y dnsmasq..."
  MSG_PKG_OK="✅ Dependencias instaladas"
  MSG_IFACES="🔍 Interfaces de red detectadas:"
  MSG_ETH="📡 Interfaz de internet (Ethernet)"
  MSG_WIFI="📶 Interfaz WiFi (punto de acceso)"
  MSG_CONFIG="⚙️  Configuración del punto de acceso WiFi"
  MSG_SSID="📶 Nombre de la red (SSID)"
  MSG_PASS="🔑 Contraseña (mínimo 8 caracteres)"
  MSG_BAND="📡 Banda [2.4/5] (por defecto: 5)"
  MSG_COUNTRY="🌍 Código de país (por defecto: CO)"
  MSG_CONFIG_OK="✅ Configuración guardada"
  MSG_HOSTAPD_OK="✅ hostapd configurado"
  MSG_DNSMASQ_OK="✅ dnsmasq configurado"
  MSG_IP_OK="✅ IP estática configurada"
  MSG_NAT_OK="✅ NAT y reenvío configurados"
  MSG_CMD_OK="✅ Comandos instalados: activar-net / activar-wifi"
  MSG_SVC_OK="✅ Servicios habilitados"
  MSG_DONE="🎉 repeat-me instalado correctamente!"
  MSG_NET="activar-net   → Iniciar repetidor"
  MSG_WIFI_CMD="activar-wifi  → Volver a WiFi normal"
  MSG_WARN="⚠️  Siempre conéctate por SSH via Ethernet antes de cambiar de modo!"
  MSG_REBOOT="Reiniciando en 5 segundos... (Ctrl+C para cancelar)"
else
  MSG_PKG="📦 Installing hostapd and dnsmasq..."
  MSG_PKG_OK="✅ Dependencies installed"
  MSG_IFACES="🔍 Detected network interfaces:"
  MSG_ETH="📡 Internet interface (Ethernet)"
  MSG_WIFI="📶 WiFi interface (AP)"
  MSG_CONFIG="⚙️  WiFi Access Point Configuration"
  MSG_SSID="📶 Network name (SSID)"
  MSG_PASS="🔑 Password (min 8 chars)"
  MSG_BAND="📡 Band [2.4/5] (default: 5)"
  MSG_COUNTRY="🌍 Country code (default: CO)"
  MSG_CONFIG_OK="✅ Config saved"
  MSG_HOSTAPD_OK="✅ hostapd configured"
  MSG_DNSMASQ_OK="✅ dnsmasq configured"
  MSG_IP_OK="✅ Static IP configured"
  MSG_NAT_OK="✅ NAT and forwarding configured"
  MSG_CMD_OK="✅ Commands installed: activar-net / activar-wifi"
  MSG_SVC_OK="✅ Services enabled"
  MSG_DONE="🎉 repeat-me installed successfully!"
  MSG_NET="activar-net   → Start repeater"
  MSG_WIFI_CMD="activar-wifi  → Return to normal WiFi"
  MSG_WARN="⚠️  Always SSH via Ethernet before switching modes!"
  MSG_REBOOT="Rebooting in 5 seconds... (Ctrl+C to cancel)"
fi

# ── Detect package manager ──────────────────
detect_pkg_manager() {
  if command -v apt &>/dev/null; then
    PKG="apt"
  elif command -v dnf &>/dev/null; then
    PKG="dnf"
  elif command -v pacman &>/dev/null; then
    PKG="pacman"
  else
    echo -e "${RED}❌ Unsupported package manager${NC}"
    exit 1
  fi
  echo -e "${GREEN}✅ Package manager: $PKG${NC}"
}

# ── Install dependencies ────────────────────
install_deps() {
  echo -e "${YELLOW}$MSG_PKG${NC}"
  case $PKG in
    apt)
      apt update -q && apt install -y hostapd dnsmasq iptables-persistent
      ;;
    dnf)
      dnf install -y hostapd dnsmasq iptables-services
      ;;
    pacman)
      pacman -Sy --noconfirm hostapd dnsmasq iptables
      ;;
  esac
  echo -e "${GREEN}$MSG_PKG_OK${NC}"
}

# ── Detect interfaces ───────────────────────
detect_interfaces() {
  echo ""
  echo -e "${BLUE}$MSG_IFACES${NC}"
  ip link show | grep -E "^[0-9]+:" | awk '{print $2}' | tr -d ':' | grep -v lo
  echo ""

  ETH_AUTO=$(ip link show | grep -E "^[0-9]+:" | awk '{print $2}' | tr -d ':' | grep -v lo | grep -v wlan | grep -v tailscale | grep -v docker | grep -v br- | head -1)
  WIFI_AUTO=$(ip link show | grep -E "^[0-9]+:" | awk '{print $2}' | tr -d ':' | grep wlan | head -1)

  read -p "$MSG_ETH [$ETH_AUTO]: " ETH_IF
  ETH_IF=${ETH_IF:-$ETH_AUTO}

  read -p "$MSG_WIFI [$WIFI_AUTO]: " WIFI_IF
  WIFI_IF=${WIFI_IF:-$WIFI_AUTO}

  echo -e "${GREEN}✅ Ethernet: $ETH_IF | WiFi AP: $WIFI_IF${NC}"
}

# ── Get AP config ───────────────────────────
get_ap_config() {
  echo ""
  echo -e "${BLUE}$MSG_CONFIG${NC}"
  echo ""
  read -p "$MSG_SSID: " SSID
  read -s -p "$MSG_PASS: " PASS
  echo ""
  read -p "$MSG_BAND: " BAND
  BAND=${BAND:-5}

  if [ "$BAND" = "5" ]; then
    HW_MODE="a"
    CHANNEL="36"
  else
    HW_MODE="g"
    CHANNEL="6"
  fi

  read -p "$MSG_COUNTRY: " COUNTRY
  COUNTRY=${COUNTRY:-CO}

  echo -e "${GREEN}$MSG_CONFIG_OK${NC}"
}

# ── Write hostapd config ────────────────────
write_hostapd() {
  cat > /etc/hostapd/hostapd.conf << EOF
interface=$WIFI_IF
driver=nl80211
ssid=$SSID
hw_mode=$HW_MODE
channel=$CHANNEL
country_code=$COUNTRY
ieee80211d=1
ieee80211h=0
ieee80211n=1
ieee80211ac=1
wmm_enabled=1
auth_algs=1
wpa=2
wpa_passphrase=$PASS
wpa_key_mgmt=WPA-PSK
rsn_pairwise=CCMP
EOF
  sed -i 's|#DAEMON_CONF=""|DAEMON_CONF="/etc/hostapd/hostapd.conf"|' /etc/default/hostapd
  echo -e "${GREEN}$MSG_HOSTAPD_OK${NC}"
}

# ── Write dnsmasq config ────────────────────
write_dnsmasq() {
  [ -f /etc/dnsmasq.conf ] && mv /etc/dnsmasq.conf /etc/dnsmasq.conf.backup
  cat > /etc/dnsmasq.conf << EOF
interface=$WIFI_IF
dhcp-range=192.168.4.2,192.168.4.100,255.255.255.0,24h
domain=local
address=/gw.local/192.168.4.1
EOF
  echo -e "${GREEN}$MSG_DNSMASQ_OK${NC}"
}

# ── Write static IP ─────────────────────────
write_dhcpcd() {
  if grep -q "interface $WIFI_IF" /etc/dhcpcd.conf 2>/dev/null; then
    echo -e "${YELLOW}⚠️  dhcpcd already has $WIFI_IF config, skipping${NC}"
  else
    cat >> /etc/dhcpcd.conf << EOF

interface $WIFI_IF
    static ip_address=192.168.4.1/24
    nohook wpa_supplicant
EOF
  fi
  echo -e "${GREEN}$MSG_IP_OK${NC}"
}

# ── Setup iptables ──────────────────────────
setup_iptables() {
  echo 1 > /proc/sys/net/ipv4/ip_forward
  sed -i 's/#net.ipv4.ip_forward=1/net.ipv4.ip_forward=1/' /etc/sysctl.conf
  iptables -t nat -A POSTROUTING -o $ETH_IF -j MASQUERADE
  iptables -A FORWARD -i $WIFI_IF -o $ETH_IF -j ACCEPT
  iptables -A FORWARD -i $ETH_IF -o $WIFI_IF -m state --state RELATED,ESTABLISHED -j ACCEPT
  netfilter-persistent save 2>/dev/null || true
  echo -e "${GREEN}$MSG_NAT_OK${NC}"
}

# ── Install commands ────────────────────────
install_commands() {
  cat > /usr/local/bin/activar-net << EOF
#!/bin/bash
echo "🔴 Stopping WiFi client..."
sudo systemctl stop wpa_supplicant
sudo systemctl mask wpa_supplicant
echo "📡 Starting repeater..."
sudo systemctl restart hostapd
sudo systemctl restart dnsmasq
sudo ip addr add 192.168.4.1/24 dev $WIFI_IF 2>/dev/null
echo "✅ $SSID is now active!"
EOF

  cat > /usr/local/bin/activar-wifi << EOF
#!/bin/bash
echo "🔴 Stopping repeater..."
sudo systemctl stop hostapd
echo "📶 Starting WiFi client..."
sudo systemctl unmask wpa_supplicant
sudo systemctl enable wpa_supplicant
sudo systemctl start wpa_supplicant
echo "✅ WiFi client active!"
EOF

  chmod +x /usr/local/bin/activar-net
  chmod +x /usr/local/bin/activar-wifi
  echo -e "${GREEN}$MSG_CMD_OK${NC}"
}

# ── Enable services ─────────────────────────
enable_services() {
  systemctl unmask hostapd
  systemctl enable hostapd
  systemctl enable dnsmasq
  systemctl mask wpa_supplicant
  ip addr add 192.168.4.1/24 dev $WIFI_IF 2>/dev/null
  echo -e "${GREEN}$MSG_SVC_OK${NC}"
}

# ── Main ────────────────────────────────────
detect_pkg_manager
install_deps
detect_interfaces
get_ap_config
write_hostapd
write_dnsmasq
write_dhcpcd
setup_iptables
install_commands
enable_services

echo ""
echo -e "${GREEN}$MSG_DONE${NC}"
echo ""
echo -e "  ${BLUE}$MSG_NET${NC} (${SSID})"
echo -e "  ${BLUE}$MSG_WIFI_CMD${NC}"
echo ""
echo -e "${YELLOW}$MSG_WARN${NC}"
echo ""
echo -e "$MSG_REBOOT"
sleep 5
reboot
