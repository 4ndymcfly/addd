**English** · [Español](README.es.md)

# ADDD - Advanced Domain DNS Daemon

<div align="center">

![Version](https://img.shields.io/badge/version-2.0-blue?style=for-the-badge)
![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)
![Bash](https://img.shields.io/badge/bash-5.0+-orange?style=for-the-badge&logo=gnu-bash)
![Platform](https://img.shields.io/badge/platform-linux-lightgrey?style=for-the-badge&logo=linux)

**Professional /etc/hosts management tool for penetration testing and CTF challenges**

[Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [Examples](#-examples) • [Troubleshooting](#-troubleshooting)

</div>

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Installation](#-installation)
- [Usage](#-usage)
- [Command Reference](#-command-reference)
- [Examples](#-examples)
- [Common Use Cases](#-common-use-cases)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)

---

## 🎯 Overview

**ADDD** is a powerful Bash script designed to simplify `/etc/hosts` file management during penetration testing, CTF competitions, and general system administration. It provides an intuitive interface with color-coded output, automatic backups, and comprehensive error handling.

### Why ADDD?

During penetration testing and CTF challenges, you often need to:
- Quickly add discovered subdomains to `/etc/hosts`
- Manage multiple domains pointing to the same IP
- Clean up entries after completing a challenge
- Search for previously added domains

ADDD streamlines all these tasks with simple commands and prevents common mistakes like duplicate entries or invalid IPs.

---

## ✨ Features

### Core Functionality
- ✅ **Add domains** - Single or multiple domains to any IP address
- ✅ **List entries** - View all custom DNS entries in a formatted table
- ✅ **Search domains** - Quickly find which IP a domain points to
- ✅ **Remove domains** - Delete specific domains without affecting others
- ✅ **Edit entries** - Change a domain's IP address
- ✅ **Clean all** - Remove all custom entries at once

### Safety & Reliability
- 🔒 **Automatic backups** - Creates `/etc/hosts.old` before first modification
- ✅ **IP validation** - Prevents invalid IP addresses
- 🔍 **Duplicate detection** - Avoids creating duplicate entries
- 🎨 **Color-coded output** - Easy to read success/error messages
- 📊 **Summary reports** - Shows what was added, skipped, or removed

### Smart Management
- 🔄 **Intelligent merging** - Automatically adds domains to existing IP entries
- 🧹 **Clean removal** - Removes entire line if last domain or just the domain if others exist
- 🔎 **Pattern matching** - Uses word boundaries to prevent partial matches
- 📝 **Organized structure** - Keeps custom entries under `# Others` section

---

## 🚀 Installation

### Quick Install (Recommended)

```bash
# Clone the repository
git clone https://github.com/4ndymcfly/addd.git

# Navigate to directory
cd addd

# Make executable
chmod +x addd.sh

# Optional: Install globally
sudo cp addd.sh /usr/local/bin/addd
```

### Manual Installation

```bash
# Download the script
wget https://raw.githubusercontent.com/4ndymcfly/addd/main/addd.sh

# Make executable
chmod +x addd.sh

# Move to PATH (optional)
sudo mv addd.sh /usr/local/bin/addd
```

### Verify Installation

```bash
sudo ./addd.sh --help
# or if installed globally:
sudo addd --help
```

---

## 📖 Usage

**All commands require root privileges (sudo)**

```bash
sudo addd.sh [OPTIONS] [ARGUMENTS]
```

### Basic Syntax

| Command | Description |
|---------|-------------|
| `addd.sh <IP> <domain>` | Add a single domain |
| `addd.sh <IP> <domain1> <domain2> ...` | Add multiple domains to same IP |
| `addd.sh -l` | List all custom entries |
| `addd.sh -s <domain>` | Search for a domain |
| `addd.sh -r <domain>` | Remove a specific domain |
| `addd.sh -e <domain> <new_ip>` | Edit domain's IP address |
| `addd.sh -c` | Clean all custom entries |
| `addd.sh -h` | Show help |

---

## 🔧 Command Reference

### Add Domain(s)

```bash
# Add single domain
sudo addd.sh 10.10.10.50 contoso.htb

# Add multiple domains to same IP
sudo addd.sh 10.10.10.50 contoso.htb www.contoso.htb admin.contoso.htb
```

**Output:**
```
[+] Backup created: /etc/hosts.old
[+] Added new entry: 10.10.10.50 contoso.htb
[+] Added 'www.contoso.htb' to existing IP 10.10.10.50
[+] Added 'admin.contoso.htb' to existing IP 10.10.10.50

Summary: 3 added, 0 skipped
```

### List Entries

```bash
sudo addd.sh --list
# or
sudo addd.sh -l
```

**Output:**
```
═══════════════════════════════════════════════════════════════
Custom DNS Entries in /etc/hosts:
═══════════════════════════════════════════════════════════════
IP Address      Domain(s)
10.10.10.50     contoso.htb www.contoso.htb admin.contoso.htb
10.10.10.60     example.htb api.example.htb
```

### Search Domain

```bash
sudo addd.sh --search contoso.htb
# or
sudo addd.sh -s contoso.htb
```

**Output:**
```
Searching for 'contoso.htb'...

[+] Found: contoso.htb → 10.10.10.50
```

### Remove Domain

```bash
sudo addd.sh --remove admin.contoso.htb
# or
sudo addd.sh -r admin.contoso.htb
```

**Output:**
```
[+] Removed 'admin.contoso.htb' from IP 10.10.10.50 in /etc/hosts
```

### Edit Domain's IP

```bash
sudo addd.sh --edit contoso.htb 10.10.10.60
# or
sudo addd.sh -e contoso.htb 10.10.10.60
```

**Output:**
```
[+] Updated 'contoso.htb': 10.10.10.50 → 10.10.10.60
```

### Clean All Entries

```bash
sudo addd.sh --clean
# or
sudo addd.sh -c
```

**Output:**
```
[+] All custom entries have been removed from /etc/hosts
```

---

## 💡 Examples

### Scenario 1: Starting a HackTheBox Machine

```bash
# Add the machine's IP and hostname
sudo addd.sh 10.10.10.50 soccer.htb

# Later, discover subdomains during enumeration
sudo addd.sh 10.10.10.50 soc-player.soccer.htb

# List all entries to verify
sudo addd.sh -l
```

### Scenario 2: CTF with Multiple Services

```bash
# Add main domain and discovered subdomains
sudo addd.sh 192.168.1.100 ctf.local www.ctf.local admin.ctf.local api.ctf.local

# Search for a specific subdomain
sudo addd.sh -s admin.ctf.local

# Remove a subdomain that's no longer needed
sudo addd.sh -r api.ctf.local
```

### Scenario 3: Managing Multiple Targets

```bash
# Add different targets
sudo addd.sh 10.10.10.50 target1.htb
sudo addd.sh 10.10.10.60 target2.htb www.target2.htb
sudo addd.sh 10.10.10.70 target3.htb

# List all targets
sudo addd.sh -l

# Target IP changed? Update it
sudo addd.sh -e target2.htb 10.10.10.65

# Finished with all targets? Clean up
sudo addd.sh -c
```

### Scenario 4: Subdomain Discovery Workflow

```bash
# Initial target
sudo addd.sh 10.10.10.50 example.htb

# Found subdomains via gobuster/ffuf
sudo addd.sh 10.10.10.50 admin.example.htb dev.example.htb staging.example.htb

# Found more during testing
sudo addd.sh 10.10.10.50 api.example.htb cdn.example.htb

# Verify all added correctly
sudo addd.sh -l
```

---

## 🎯 Common Use Cases

### HackTheBox / TryHackMe / CTF Platforms

```bash
# Standard workflow
sudo addd.sh <MACHINE_IP> <machine>.htb
sudo addd.sh -s <machine>.htb  # Verify it was added
# ... perform your testing ...
sudo addd.sh -c  # Clean up when done
```

### Web Application Pentesting

```bash
# Add discovered virtual hosts
sudo addd.sh 192.168.1.50 app.company.local admin.company.local

# Update IP if moved to different environment
sudo addd.sh -e app.company.local 10.0.0.50
sudo addd.sh -e admin.company.local 10.0.0.50
```

### Local Development Testing

```bash
# Set up local dev environment
sudo addd.sh 127.0.0.1 myapp.local api.myapp.local admin.myapp.local

# List to verify
sudo addd.sh -l
```

---

## 🛠️ Troubleshooting

### Permission Denied

**Problem:** `Permission denied` error when running the script

**Solution:**
```bash
# Ensure you're running with sudo
sudo ./addd.sh <arguments>

# Or make sure the script is executable
chmod +x addd.sh
```

### Invalid IP Address

**Problem:** `Invalid IP address format` error

**Solution:**
- Verify the IP format is correct (e.g., `10.10.10.50`, not `10.10.10.256`)
- Each octet must be 0-255

```bash
# ✅ Correct
sudo addd.sh 10.10.10.50 example.htb

# ❌ Incorrect
sudo addd.sh 10.10.10.256 example.htb
```

### Domain Already Exists

**Problem:** Domain already exists in `/etc/hosts`

**Solution:**
```bash
# Search where it currently points
sudo addd.sh -s domain.htb

# Option 1: Remove and re-add
sudo addd.sh -r domain.htb
sudo addd.sh <new_ip> domain.htb

# Option 2: Use edit command
sudo addd.sh -e domain.htb <new_ip>
```

### Can't Find Domain

**Problem:** Cannot find a domain you know you added

**Solution:**
```bash
# List all entries to see what's there
sudo addd.sh -l

# Check if it's in a different section of /etc/hosts
cat /etc/hosts | grep domain.htb

# Search using the tool
sudo addd.sh -s domain.htb
```

### Backup Not Created

**Problem:** Want to restore but no `/etc/hosts.old` exists

**Solution:**
- The backup is only created on the first modification
- If you need to restore, copy from your system backup or:

```bash
# Manual backup before using
sudo cp /etc/hosts /etc/hosts.backup

# Restore if needed
sudo cp /etc/hosts.backup /etc/hosts
```

### Colors Not Showing

**Problem:** Color codes appearing as text instead of colors

**Solution:**
- Ensure your terminal supports ANSI colors
- Try a different terminal emulator (e.g., GNOME Terminal, iTerm2, Windows Terminal)

---

## 📸 Screenshots

### Help Screen
```
═══════════════════════════════════════════════════════════════
  ADDD - Advanced Domain DNS Daemon v2.0
  /etc/hosts management tool for pentesting
═══════════════════════════════════════════════════════════════

USAGE:
  ./addd.sh <IP> <domain> [domain2] [domain3] ...  # Add domain(s) to IP
  ./addd.sh -l | --list                            # List all custom entries
  ./addd.sh -s | --search <domain>                  # Search for a domain
  ./addd.sh -r | --remove <domain>                  # Remove a specific domain
  ./addd.sh -c | --clean                           # Remove all custom entries
  ./addd.sh -e | --edit <domain> <new_ip>            # Edit domain's IP
  ./addd.sh -h | --help                            # Show this help
```

---

## 🤝 Contributing

Contributions are welcome! Feel free to:

- 🐛 Report bugs
- 💡 Suggest new features
- 🔧 Submit pull requests
- 📖 Improve documentation

### Development

```bash
# Fork and clone the repo
git clone https://github.com/yourusername/addd.git
cd addd

# Make your changes
# Test thoroughly with different scenarios

# Submit a PR
```

---

## 📄 License

This project is licensed under the MIT License - see the repository for details.

---

## 👤 Author

**4ndyMcFly**

- 🌐 Website: [hackingepico.com](https://hackingepico.com)
- 💼 LinkedIn: [andres-lorente]([REDACTED])
- 🐙 GitHub: [@4ndymcfly](https://github.com/4ndymcfly)
- 🎯 HackTheBox: [Profile](https://app.hackthebox.com/profile/1357718)

---

## 🙏 Acknowledgments

- Inspired by the needs of the pentesting and CTF community
- Built for efficiency during HackTheBox, TryHackMe, and CTF challenges
- Thanks to all contributors and users providing feedback

---

## 📊 Project Stats

![GitHub stars](https://img.shields.io/github/stars/4ndymcfly/addd?style=social)
![GitHub forks](https://img.shields.io/github/forks/4ndymcfly/addd?style=social)
![GitHub watchers](https://img.shields.io/github/watchers/4ndymcfly/addd?style=social)

---

<div align="center">

**⭐ If you find this tool useful, please consider giving it a star! ⭐**

Made with ❤️ for the pentesting community

[Report Bug](https://github.com/4ndymcfly/addd/issues) • [Request Feature](https://github.com/4ndymcfly/addd/issues)

</div>
