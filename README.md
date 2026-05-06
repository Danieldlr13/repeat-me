# 📡 repeat-me

**Universal Linux WiFi Repeater** — Turn any Linux device into a WiFi access point in minutes.

![Linux](https://img.shields.io/badge/Linux-Compatible-green)
![Raspberry Pi](https://img.shields.io/badge/Raspberry%20Pi-Supported-red)
![License](https://img.shields.io/badge/License-MIT-blue)

---

## ✨ Features

- 🚀 One-command installation
- 🔍 Auto-detects network interfaces
- 📡 Supports 2.4GHz and 5GHz
- 🌍 Multi-distro support (Debian, Ubuntu, Fedora, Arch)
- 🔀 Easy switch between repeater and normal WiFi mode
- 💾 Persistent across reboots

---

## 📋 Requirements

- Linux (Debian/Ubuntu/Raspberry Pi OS, Fedora, Arch)
- WiFi interface (built-in or USB adapter)
- Ethernet connection (to receive internet)

### Tested on
| Device | OS | Status |
|---|---|---|
| Raspberry Pi 4 | Raspberry Pi OS | ✅ |
| Raspberry Pi 3B+ | Raspberry Pi OS | ✅ |
| Generic laptop | Ubuntu 22.04 | ✅ |

---

## ⚡ Quick Install

```bash
git clone https://github.com/yourusername/repeat-me.git
cd repeat-me
sudo bash install.sh
```

The installer will ask you:
- Which interface receives internet (Ethernet)
- Which interface broadcasts WiFi
- Network name (SSID) and password
- Band: 2.4GHz or 5GHz
- Country code

---

## 🎮 Usage

After installation, two commands are available:

```bash
activar-net    # Start the repeater
activar-wifi   # Return to normal WiFi client mode
```

> ⚠️ **Important:** Always connect via SSH through Ethernet before switching modes, otherwise you'll lose your SSH session.

---

## 🏗️ How it works

```
Internet → Ethernet (eth0) → Linux Device → WiFi AP (wlan0) → Your devices
```

**Components:**
- `hostapd` — Creates the WiFi access point
- `dnsmasq` — DHCP server (assigns IPs to connected devices)
- `iptables` — NAT routing (shares internet from Ethernet to WiFi)

---

## 📊 Performance (Raspberry Pi 4)

| Metric | Direct Router | repeat-me |
|---|---|---|
| Download | 92 Mbps | 50 Mbps |
| Upload | 15 Mbps | 20 Mbps |
| Ping | 31 ms | 65 ms |

> Speed loss is normal for any software repeater. For gaming, use direct connection.

---

## 🔧 Manual Configuration

Config files are located at:

```
/etc/hostapd/hostapd.conf    # WiFi AP settings
/etc/dnsmasq.conf            # DHCP settings
/etc/dhcpcd.conf             # Static IP settings
```

---

## 🐛 Troubleshooting

**Network not visible:**
```bash
sudo systemctl status hostapd
sudo journalctl -u hostapd -n 30
```

**Connected but no internet:**
```bash
sudo iptables -t nat -L -v
cat /proc/sys/net/ipv4/ip_forward  # should be 1
```

**wpa_supplicant conflict:**
```bash
sudo systemctl mask wpa_supplicant
sudo systemctl restart hostapd
```

---

## 🤝 Contributing

PRs welcome! Especially for:
- Support for more distros
- Better 5GHz channel detection
- Web UI for configuration

---

## 📄 License

MIT License — use it freely, share it openly.

---

*Built with ❤️ from Medellín, Colombia 🇨🇴*
