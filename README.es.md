[English](README.md) · **Español**

# ADDD - Advanced Domain DNS Daemon

<div align="center">

![Version](https://img.shields.io/badge/version-2.0-blue?style=for-the-badge)
![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)
![Bash](https://img.shields.io/badge/bash-5.0+-orange?style=for-the-badge&logo=gnu-bash)
![Platform](https://img.shields.io/badge/platform-linux-lightgrey?style=for-the-badge&logo=linux)

**Herramienta profesional de gestión de /etc/hosts para pruebas de penetración y desafíos CTF**

[Características](#-características) • [Instalación](#-instalación) • [Uso](#-uso) • [Ejemplos](#-ejemplos) • [Solución de Problemas](#-solución-de-problemas)

</div>

---

## 📋 Tabla de Contenidos

- [Descripción General](#-descripción-general)
- [Características](#-características)
- [Instalación](#-instalación)
- [Uso](#-uso)
- [Referencia de Comandos](#-referencia-de-comandos)
- [Ejemplos](#-ejemplos)
- [Casos de Uso Comunes](#-casos-de-uso-comunes)
- [Solución de Problemas](#-solución-de-problemas)
- [Contribución](#-contribución)

---

## 🎯 Descripción General

**ADDD** es un potente script de Bash diseñado para simplificar la gestión del archivo `/etc/hosts` durante pruebas de penetración, competiciones CTF y administración general del sistema. Proporciona una interfaz intuitiva con salida codificada por colores, copias de seguridad automáticas y un manejo integral de errores.

### ¿Por qué ADDD?

Durante las pruebas de penetración y los desafíos CTF, a menudo necesitas:
- Agregar rápidamente subdominios descubiertos a `/etc/hosts`
- Gestionar múltiples dominios que apuntan a la misma IP
- Limpiar entradas después de completar un desafío
- Buscar dominios agregados previamente

ADDD agiliza todas estas tareas con comandos sencillos y evita errores comunes como entradas duplicadas o IPs inválidas.

---

## ✨ Características

### Funcionalidad Principal
- ✅ **Agregar dominios** - Dominios únicos o múltiples a cualquier dirección IP
- ✅ **Listar entradas** - Ver todas las entradas DNS personalizadas en una tabla formateada
- ✅ **Buscar dominios** - Encontrar rápidamente a qué IP apunta un dominio
- ✅ **Eliminar dominios** - Borrar dominios específicos sin afectar a los demás
- ✅ **Editar entradas** - Cambiar la dirección IP de un dominio
- ✅ **Limpiar todo** - Eliminar todas las entradas personalizadas a la vez

### Seguridad y Fiabilidad
- 🔒 **Copias de seguridad automáticas** - Crea `/etc/hosts.old` antes de la primera modificación
- ✅ **Validación de IP** - Evita direcciones IP inválidas
- 🔍 **Detección de duplicados** - Evita la creación de entradas duplicadas
- 🎨 **Salida codificada por colores** - Mensajes de éxito/error fáciles de leer
- 📊 **Informes de resumen** - Muestra qué se agregó, se omitió o se eliminó

### Gestión Inteligente
- 🔄 **Fusión inteligente** - Agrega automáticamente dominios a entradas de IP existentes
- 🧹 **Eliminación limpia** - Elimina la línea completa si es el último dominio, o solo el dominio si existen otros
- 🔎 **Coincidencia de patrones** - Utiliza límites de palabras para evitar coincidencias parciales
- 📝 **Estructura organizada** - Mantiene las entradas personalizadas bajo la sección `# Others`

---

## 🚀 Instalación

### Instalación Rápida (Recomendado)

```bash
# Clonar el repositorio
git clone https://github.com/4ndymcfly/addd.git

# Navegar al directorio
cd addd

# Hacer ejecutable
chmod +x addd.sh

# Opcional: Instalar globalmente
sudo cp addd.sh /usr/local/bin/addd
```

### Instalación Manual

```bash
# Descargar el script
wget https://raw.githubusercontent.com/4ndymcfly/addd/main/addd.sh

# Hacer ejecutable
chmod +x addd.sh

# Mover al PATH (opcional)
sudo mv addd.sh /usr/local/bin/addd
```

### Verificar Instalación

```bash
sudo ./addd.sh --help
# o si se instaló globalmente:
sudo addd --help
```

---

## 📖 Uso

**Todos los comandos requieren privilegios de root (sudo)**

```bash
sudo addd.sh [OPTIONS] [ARGUMENTS]
```

### Sintaxis Básica

| Comando | Descripción |
|---------|-------------|
| `addd.sh <IP> <domain>` | Agregar un solo dominio |
| `addd.sh <IP> <domain1> <domain2> ...` | Agregar múltiples dominios a la misma IP |
| `addd.sh -l` | Listar todas las entradas personalizadas |
| `addd.sh -s <domain>` | Buscar un dominio |
| `addd.sh -r <domain>` | Eliminar un dominio específico |
| `addd.sh -e <domain> <new_ip>` | Editar la dirección IP de un dominio |
| `addd.sh -c` | Limpiar todas las entradas personalizadas |
| `addd.sh -h` | Mostrar ayuda |

---

## 🔧 Referencia de Comandos

### Agregar Dominio(s)

```bash
# Agregar dominio único
sudo addd.sh 10.10.10.50 contoso.htb

# Agregar múltiples dominios a la misma IP
sudo addd.sh 10.10.10.50 contoso.htb www.contoso.htb admin.contoso.htb
```

**Salida:**
```
[+] Backup created: /etc/hosts.old
[+] Added new entry: 10.10.10.50 contoso.htb
[+] Added 'www.contoso.htb' to existing IP 10.10.10.50
[+] Added 'admin.contoso.htb' to existing IP 10.10.10.50

Summary: 3 added, 0 skipped
```

### Listar Entradas

```bash
sudo addd.sh --list
# o
sudo addd.sh -l
```

**Salida:**
```
═══════════════════════════════════════════════════════════════
Custom DNS Entries in /etc/hosts:
═══════════════════════════════════════════════════════════════
IP Address      Domain(s)
10.10.10.50     contoso.htb www.contoso.htb admin.contoso.htb
10.10.10.60     example.htb api.example.htb
```

### Buscar Dominio

```bash
sudo addd.sh --search contoso.htb
# o
sudo addd.sh -s contoso.htb
```

**Salida:**
```
Searching for 'contoso.htb'...

[+] Found: contoso.htb → 10.10.10.50
```

### Eliminar Dominio

```bash
sudo addd.sh --remove admin.contoso.htb
# o
sudo addd.sh -r admin.contoso.htb
```

**Salida:**
```
[+] Removed 'admin.contoso.htb' from IP 10.10.10.50 in /etc/hosts
```

### Editar IP de Dominio

```bash
sudo addd.sh --edit contoso.htb 10.10.10.60
# o
sudo addd.sh -e contoso.htb 10.10.10.60
```

**Salida:**
```
[+] Updated 'contoso.htb': 10.10.10.50 → 10.10.10.60
```

### Limpiar Todas las Entradas

```bash
sudo addd.sh --clean
# o
sudo addd.sh -c
```

**Salida:**
```
[+] All custom entries have been removed from /etc/hosts
```

---

## 💡 Ejemplos

### Escenario 1: Iniciando una Máquina de HackTheBox

```bash
# Agregar la IP y el hostname de la máquina
sudo addd.sh 10.10.10.50 soccer.htb

# Más tarde, descubrir subdominios durante la enumeración
sudo addd.sh 10.10.10.50 soc-player.soccer.htb

# Listar todas las entradas para verificar
sudo addd.sh -l
```

### Escenario 2: CTF con Múltiples Servicios

```bash
# Agregar dominio principal y subdominios descubiertos
sudo addd.sh 192.168.1.100 ctf.local www.ctf.local admin.ctf.local api.ctf.local

# Buscar un subdominio específico
sudo addd.sh -s admin.ctf.local

# Eliminar un subdominio que ya no es necesario
sudo addd.sh -r api.ctf.local
```

### Escenario 3: Gestionando Múltiples Objetivos

```bash
# Agregar diferentes objetivos
sudo addd.sh 10.10.10.50 target1.htb
sudo addd.sh 10.10.10.60 target2.htb www.target2.htb
sudo addd.sh 10.10.10.70 target3.htb

# Listar todos los objetivos
sudo addd.sh -l

# ¿Cambió la IP del objetivo? Actualizarla
sudo addd.sh -e target2.htb 10.10.10.65

# ¿Terminaste con todos los objetivos? Limpiar
sudo addd.sh -c
```

### Escenario 4: Flujo de Trabajo de Descubrimiento de Subdominios

```bash
# Objetivo inicial
sudo addd.sh 10.10.10.50 example.htb

# Subdominios encontrados mediante gobuster/ffuf
sudo addd.sh 10.10.10.50 admin.example.htb dev.example.htb staging.example.htb

# Más subdominios encontrados durante las pruebas
sudo addd.sh 10.10.10.50 api.example.htb cdn.example.htb

# Verificar que todo se agregó correctamente
sudo addd.sh -l
```

---

## 🎯 Casos de Uso Comunes

### Plataformas HackTheBox / TryHackMe / CTF

```bash
# Flujo estándar
sudo addd.sh <MACHINE_IP> <machine>.htb
sudo addd.sh -s <machine>.htb  # Verificar que fue agregado
# ... realizar las pruebas ...
sudo addd.sh -c  # Limpiar al terminar
```

### Pentesting de Aplicaciones Web

```bash
# Agregar hosts virtuales descubiertos
sudo addd.sh 192.168.1.50 app.company.local admin.company.local

# Actualizar IP si se movió a un entorno diferente
sudo addd.sh -e app.company.local 10.0.0.50
sudo addd.sh -e admin.company.local 10.0.0.50
```

### Pruebas de Desarrollo Local

```bash
# Configurar entorno de desarrollo local
sudo addd.sh 127.0.0.1 myapp.local api.myapp.local admin.myapp.local

# Listar para verificar
sudo addd.sh -l
```

---

## 🛠️ Solución de Problemas

### Permiso Denegado (Permission Denied)

**Problema:** Error `Permission denied` al ejecutar el script

**Solución:**
```bash
# Asegúrate de estar ejecutando con sudo
sudo ./addd.sh <arguments>

# O asegúrate de que el script sea ejecutable
chmod +x addd.sh
```

### Dirección IP Inválida

**Problema:** Error `Invalid IP address format`

**Solución:**
- Verifica que el formato de la IP sea correcto (ej., `10.10.10.50`, no `10.10.10.256`)
- Cada octeto debe estar entre 0-255

```bash
# ✅ Correcto
sudo addd.sh 10.10.10.50 example.htb

# ❌ Incorrecto
sudo addd.sh 10.10.10.256 example.htb
```

### El Dominio Ya Existe

**Problema:** El dominio ya existe en `/etc/hosts`

**Solución:**
```bash
# Busca a dónde apunta actualmente
sudo addd.sh -s domain.htb

# Opción 1: Eliminar y volver a agregar
sudo addd.sh -r domain.htb
sudo addd.sh <new_ip> domain.htb

# Opción 2: Usar el comando editar
sudo addd.sh -e domain.htb <new_ip>
```

### No se Encuentra el Dominio

**Problema:** No puedes encontrar un dominio que sabes que agregaste

**Solución:**
```bash
# Listar todas las entradas para ver qué hay
sudo addd.sh -l

# Verificar si está en una sección diferente de /etc/hosts
cat /etc/hosts | grep domain.htb

# Buscar usando la herramienta
sudo addd.sh -s domain.htb
```

### Copia de Seguridad no Creada

**Problema:** Quieres restaurar pero no existe `/etc/hosts.old`

**Solución:**
- La copia de seguridad solo se crea en la primera modificación.
- Si necesitas restaurar, copia desde la copia de seguridad de tu sistema o:

```bash
# Copia de seguridad manual antes de usar
sudo cp /etc/hosts /etc/hosts.backup

# Restaurar si es necesario
sudo cp /etc/hosts.backup /etc/hosts
```

### Los Colores no se Muestran

**Problema:** Los códigos de colores aparecen como texto en lugar de colores

**Solución:**
- Asegúrate de que tu terminal soporte colores ANSI
- Prueba con un emulador de terminal diferente (ej., GNOME Terminal, iTerm2, Windows Terminal)

---

## 📸 Capturas de Pantalla

### Pantalla de Ayuda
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

## 🤝 Contribución

¡Las contribuciones son bienvenidas! Siéntete libre de:

- 🐛 Reportar errores (bugs)
- 💡 Sugerir nuevas funcionalidades
- 🔧 Enviar pull requests
- 📖 Mejorar la documentación

### Desarrollo

```bash
# Hacer fork y clonar el repositorio
git clone https://github.com/yourusername/addd.git
cd addd

# Realizar tus cambios
# Probar exhaustivamente con diferentes escenarios

# Enviar un PR
```

---

## 📄 Licencia

Este proyecto está licenciado bajo la Licencia MIT; consulta el repositorio para más detalles.

---

## 👤 Autor

**4ndyMcFly**

- 🌐 Sitio Web: [hackingepico.com](https://hackingepico.com)
- 💼 LinkedIn: [andres-lorente]([REDACTED])
- 🐙 GitHub: [@4ndymcfly](https://github.com/4ndymcfly)
- 🎯 HackTheBox: [Perfil](https://app.hackthebox.com/profile/1357718)

---

## 🙏 Agradecimientos

- Inspirado por las necesidades de la comunidad de pentesting y CTF
- Construido para la eficiencia durante los desafíos de HackTheBox, TryHackMe y CTFs
- Gracias a todos los colaboradores y usuarios que proporcionan feedback

---

## 📊 Estadísticas del Proyecto

![GitHub stars](https://img.shields.io/github/stars/4ndymcfly/addd?style=social)
![GitHub forks](https://img.shields.io/github/forks/4ndymcfly/addd?style=social)
![GitHub watchers](https://img.shields.io/github/watchers/4ndymcfly/addd?style=social)

---

<div align="center">

**⭐ Si encuentras útil esta herramienta, ¡por favor considera darle una estrella! ⭐**

Hecho con ❤️ para la comunidad de pentesting

[Reportar Bug](https://github.com/4ndymcfly/addd/issues) • [Solicitar Función](https://github.com/4ndymcfly/addd/issues)

</div>
