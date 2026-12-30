<div align="center">

<img src="assets/logo.svg" alt="Logo de addd" width="120" height="120">

# addd

**Advanced Domain DNS Daemon — gestiona `/etc/hosts` desde la terminal, pensado para pentesting y CTF.**

![Versión](https://img.shields.io/badge/version-2.0-blue)
![Licencia](https://img.shields.io/badge/license-MIT-green)
![Bash](https://img.shields.io/badge/bash-script-orange?logo=gnu-bash&logoColor=white)
![Plataforma](https://img.shields.io/badge/platform-linux-lightgrey?logo=linux&logoColor=white)

[English](README.md) · **Español**

[Instalación](#instalación) · [Inicio rápido](#inicio-rápido) · [Comandos](#comandos) · [Cómo funciona](#cómo-funciona) · [Problemas frecuentes](#problemas-frecuentes)

</div>

---

Añade, lista, busca, edita y elimina entradas de hosts sin editar `/etc/hosts` a mano cada vez que aparece un objetivo, un subdominio o un virtual host. Un único script de Bash, sin dependencias más allá de un sistema Linux con Bash.

- **Añade** uno o varios dominios a una IP; si esa IP ya tiene línea, los dominios se fusionan en ella
- **Lista** tus entradas personalizadas, **busca** a dónde apunta un dominio, **edita** su IP, **elimínalo** o **limpia** todo
- Validación de IPv4 y detección de duplicados (los dominios existentes se omiten, con resumen de añadidos/omitidos)
- Salida con colores y copia de seguridad única del archivo original (ver [Cómo funciona](#cómo-funciona))

## Instalación

```bash
git clone https://github.com/4ndymcfly/addd.git
cd addd
chmod +x addd.sh

# Opcional: instalar globalmente como `addd`
sudo cp addd.sh /usr/local/bin/addd
```

O descarga solo el script:

```bash
wget https://raw.githubusercontent.com/4ndymcfly/addd/main/addd.sh
chmod +x addd.sh
```

Verifícalo con `sudo ./addd.sh --help` (o `sudo addd --help` si lo instalaste globalmente). Todos los comandos necesitan root —el script lo comprueba antes de hacer nada, ayuda incluida— porque edita `/etc/hosts`.

> Los ejemplos usan `./addd.sh` desde la carpeta clonada. Si lo instalaste globalmente, sustituye `./addd.sh` por `addd`.

## Inicio rápido

El flujo típico en HackTheBox / TryHackMe / CTF:

```bash
# Añade la máquina y los subdominios que descubras enumerando
sudo ./addd.sh 10.10.10.50 soccer.htb
sudo ./addd.sh 10.10.10.50 soc-player.soccer.htb www.soccer.htb

# Revisa qué tienes y a dónde apunta un dominio
sudo ./addd.sh -l
sudo ./addd.sh -s soccer.htb

# ¿El objetivo cambió de IP? Apunta el dominio a la nueva
sudo ./addd.sh -e soccer.htb 10.10.10.60

# Elimina un dominio, o limpia todas tus entradas al terminar
sudo ./addd.sh -r www.soccer.htb
sudo ./addd.sh -c
```

Los mismos comandos sirven para pentesting web (virtual hosts como `app.company.local`) y desarrollo local (`sudo ./addd.sh 127.0.0.1 myapp.local api.myapp.local`).

Añadir varios dominios de una vez muestra un resumen:

```text
[+] Added new entry: 10.10.10.50 contoso.htb
[+] Added 'www.contoso.htb' to existing IP 10.10.10.50

Summary: 2 added, 0 skipped
```

## Comandos

| Comando | Qué hace |
|---|---|
| `sudo ./addd.sh <IP> <dominio> [dominio2] ...` | Añade dominio(s) a una IP |
| `sudo ./addd.sh -l` · `--list` | Lista las entradas personalizadas (sección `# Others`) |
| `sudo ./addd.sh -s <dominio>` · `--search <dominio>` | Muestra a qué IP apunta un dominio |
| `sudo ./addd.sh -r <dominio>` · `--remove <dominio>` | Elimina un dominio (y la línea si era el único) |
| `sudo ./addd.sh -e <dominio> <nueva_ip>` · `--edit <dominio> <nueva_ip>` | Mueve un dominio a otra IP |
| `sudo ./addd.sh -c` · `--clean` | Elimina todas las entradas personalizadas |
| `sudo ./addd.sh -h` · `--help` | Muestra la ayuda |

## Cómo funciona

- **Tus entradas viven bajo una sección `# Others`** al final de `/etc/hosts`, creada automáticamente en el primer uso. El listado muestra esa sección; buscar, eliminar y editar recorren todo el archivo.
- **Copia de seguridad:** antes de la primera modificación, el archivo original se copia a `/etc/hosts.old`. Se crea **una sola vez** —las ejecuciones posteriores nunca la refrescan—, así que restaura con `sudo cp /etc/hosts.old /etc/hosts` solo si quieres volver a esa primera foto. Para una copia fresca antes de una sesión, haz la tuya: `sudo cp /etc/hosts /etc/hosts.backup`.
- **La limpieza es destructiva y no pide confirmación:** `-c` borra todo desde la línea `# Others` hasta el final del archivo y vuelve a añadir la cabecera vacía. No guardes nada importante debajo de `# Others`.
- **Validación:** las IP deben ser IPv4 con cada octeto entre 0 y 255 (sin soporte IPv6); los nombres de dominio no se validan. Un dominio ya presente en cualquier parte del archivo se omite en vez de duplicarse: usa `-e` para moverlo.
- Se requiere root para todos los comandos y el script apunta a Linux (depende de `sed -i` de GNU).

## Problemas frecuentes

| Problema | Solución |
|---|---|
| `This script must be run as root` / permiso denegado | Ejecútalo con `sudo` y asegúrate de que es ejecutable: `chmod +x addd.sh` |
| `Invalid IP address format` | Usa una IPv4 válida, p. ej. `10.10.10.50`, no `10.10.10.256` |
| El dominio ya existe (omitido) | Mira a dónde apunta con `-s <dominio>` y muévelo con `-e <dominio> <nueva_ip>`, o elimínalo y vuelve a añadirlo |
| Dominio no encontrado | Lista las entradas con `-l` o revisa todo el archivo: `grep <dominio> /etc/hosts` (puede estar fuera de `# Others`) |
| No hay `/etc/hosts.old` que restaurar | La copia solo se hace en la primera modificación; haz la tuya antes de una sesión (ver arriba) |
| Los códigos de color se ven como texto | Usa un terminal con soporte de colores ANSI (GNOME Terminal, iTerm2, Windows Terminal…) |

## Contribuir

Informes de errores, ideas y pull requests son bienvenidos vía [issues](https://github.com/4ndymcfly/addd/issues). Haz fork, clona, prueba tu cambio contra una copia de un archivo hosts antes de apuntar al real y abre un PR.

## Licencia

MIT.

---

<div align="center">

Por **4ndyMcFly** · [hackingepico.com](https://hackingepico.com) · [GitHub](https://github.com/4ndymcfly) · [LinkedIn]([REDACTED]) · [HackTheBox](https://app.hackthebox.com/profile/1357718)

Hecho para la comunidad de pentesting y CTF. Si te ahorra ediciones de `/etc/hosts`, una ⭐ se agradece.

</div>
