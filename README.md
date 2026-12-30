<div align="center">

<img src="assets/logo.svg" alt="addd logo" width="120" height="120">

# addd

**Advanced Domain DNS Daemon — manage `/etc/hosts` from the terminal, built for pentesting and CTFs.**

![Version](https://img.shields.io/badge/version-2.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Bash](https://img.shields.io/badge/bash-script-orange?logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/platform-linux-lightgrey?logo=linux&logoColor=white)

**English** · [Español](README.es.md)

[Install](#install) · [Quick start](#quick-start) · [Commands](#commands) · [How it works](#how-it-works) · [Troubleshooting](#troubleshooting)

</div>

---

Add, list, search, edit and remove host entries without hand-editing `/etc/hosts` every time a target, subdomain or virtual host shows up. One Bash script, no dependencies beyond a Linux system with Bash.

- **Add** one or several domains to an IP; domains for an IP that already has a line are merged into it
- **List** your custom entries, **search** where a domain points, **edit** its IP, **remove** it, or **clean** them all
- IPv4 validation and duplicate detection (existing domains are skipped, with an added/skipped summary)
- Colour-coded output and a one-time backup of the original file (see [How it works](#how-it-works))

## Install

```bash
git clone https://github.com/4ndymcfly/addd.git
cd addd
chmod +x addd.sh

# Optional: install globally as `addd`
sudo cp addd.sh /usr/local/bin/addd
```

Or grab just the script:

```bash
wget https://raw.githubusercontent.com/4ndymcfly/addd/main/addd.sh
chmod +x addd.sh
```

Verify with `sudo ./addd.sh --help` (or `sudo addd --help` if installed globally). Every command needs root — the script checks for it before doing anything, help included — because it edits `/etc/hosts`.

> Examples below use `./addd.sh` from the cloned folder. If you installed it globally, replace `./addd.sh` with `addd`.

## Quick start

A typical HackTheBox / TryHackMe / CTF flow:

```bash
# Add the machine and the subdomains you discover while enumerating
sudo ./addd.sh 10.10.10.50 soccer.htb
sudo ./addd.sh 10.10.10.50 soc-player.soccer.htb www.soccer.htb

# Check what you have, and where a domain points
sudo ./addd.sh -l
sudo ./addd.sh -s soccer.htb

# Target moved? Point the domain at the new IP
sudo ./addd.sh -e soccer.htb 10.10.10.60

# Drop one domain, or wipe all your custom entries when you're done
sudo ./addd.sh -r www.soccer.htb
sudo ./addd.sh -c
```

The same commands cover web pentesting (virtual hosts such as `app.company.local`) and local development (`sudo ./addd.sh 127.0.0.1 myapp.local api.myapp.local`).

Adding several domains at once prints a summary:

```text
[+] Added new entry: 10.10.10.50 contoso.htb
[+] Added 'www.contoso.htb' to existing IP 10.10.10.50

Summary: 2 added, 0 skipped
```

## Commands

| Command | What it does |
|---|---|
| `sudo ./addd.sh <IP> <domain> [domain2] ...` | Add domain(s) to an IP |
| `sudo ./addd.sh -l` · `--list` | List custom entries (the `# Others` section) |
| `sudo ./addd.sh -s <domain>` · `--search <domain>` | Show which IP a domain points to |
| `sudo ./addd.sh -r <domain>` · `--remove <domain>` | Remove one domain (the line goes too if it was the only one) |
| `sudo ./addd.sh -e <domain> <new_ip>` · `--edit <domain> <new_ip>` | Move a domain to a different IP |
| `sudo ./addd.sh -c` · `--clean` | Remove all custom entries |
| `sudo ./addd.sh -h` · `--help` | Show help |

## How it works

- **Your entries live under a `# Others` section** at the end of `/etc/hosts`, created automatically on first use. Listing shows that section; search, remove and edit look through the whole file.
- **Backup:** before the first modification, the original file is copied to `/etc/hosts.old`. It is created **only once** — later runs never refresh it — so restore with `sudo cp /etc/hosts.old /etc/hosts` only if that first snapshot is what you want back. For a fresh safety copy before a session, make your own: `sudo cp /etc/hosts /etc/hosts.backup`.
- **Clean is destructive and asks for no confirmation:** `-c` deletes everything from the `# Others` line to the end of the file, then re-adds the empty header. Don't keep anything you care about below `# Others`.
- **Validation:** IPs must be IPv4 with each octet 0–255 (no IPv6 support); domain names are not validated. A domain already present anywhere in the file is skipped rather than duplicated — use `-e` to move it.
- Root is required for every command, and the script targets Linux (it relies on GNU `sed -i`).

## Troubleshooting

| Problem | Fix |
|---|---|
| `This script must be run as root` / permission denied | Run it with `sudo`, and make sure it's executable: `chmod +x addd.sh` |
| `Invalid IP address format` | Use a valid IPv4 address, e.g. `10.10.10.50`, not `10.10.10.256` |
| Domain already exists (skipped) | See where it points with `-s <domain>`, then move it with `-e <domain> <new_ip>` or remove and re-add it |
| Domain not found | List custom entries with `-l`, or check the whole file: `grep <domain> /etc/hosts` (it may sit outside `# Others`) |
| No `/etc/hosts.old` to restore | The backup is only made on the first modification; take your own copy before a session (see above) |
| Colour codes shown as raw text | Use a terminal with ANSI colour support (GNOME Terminal, iTerm2, Windows Terminal…) |

## Contributing

Bug reports, feature ideas and pull requests are welcome via [issues](https://github.com/4ndymcfly/addd/issues). Fork, clone, test your change against a copy of a hosts file before pointing it at the real one, and open a PR.

## License

MIT.

---

<div align="center">

By **4ndyMcFly** · [hackingepico.com](https://hackingepico.com) · [GitHub](https://github.com/4ndymcfly) · [LinkedIn]([REDACTED]) · [HackTheBox](https://app.hackthebox.com/profile/1357718)

Made for the pentesting and CTF community. If it saves you some `/etc/hosts` edits, a ⭐ is appreciated.

</div>
