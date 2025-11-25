#!/bin/bash

# 4ndyMcFly 2023-2025
# https://github.com/4ndymcfly/addd
# Advanced Domain DNS Daemon - /etc/hosts management tool

VERSION="2.0"

# Colors for better UX
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Check if the user is root
if [ "$(id -u)" != "0" ]; then
    echo -e "\n${RED}[!]${NC} This script must be run as root (try: sudo $0 $@)" 1>&2
    exit 1
fi

# Validate IP address format
validate_ip() {
    local ip=$1
    if [[ $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        IFS='.' read -ra ADDR <<< "$ip"
        for i in "${ADDR[@]}"; do
            if [ "$i" -gt 255 ]; then
                return 1
            fi
        done
        return 0
    fi
    return 1
}

# Display help
show_help() {
    echo -e "${CYAN}"
    echo "═══════════════════════════════════════════════════════════════"
    echo "  ADDD - Advanced Domain DNS Daemon v${VERSION}"
    echo "  /etc/hosts management tool for pentesting"
    echo "═══════════════════════════════════════════════════════════════"
    echo -e "${NC}"
    echo -e "${GREEN}USAGE:${NC}"
    echo -e "  $0 ${YELLOW}<IP>${NC} ${YELLOW}<domain>${NC} [domain2] [domain3] ...  ${BLUE}# Add domain(s) to IP${NC}"
    echo -e "  $0 ${YELLOW}-l${NC} | ${YELLOW}--list${NC}                            ${BLUE}# List all custom entries${NC}"
    echo -e "  $0 ${YELLOW}-s${NC} | ${YELLOW}--search${NC} ${YELLOW}<domain>${NC}                  ${BLUE}# Search for a domain${NC}"
    echo -e "  $0 ${YELLOW}-r${NC} | ${YELLOW}--remove${NC} ${YELLOW}<domain>${NC}                  ${BLUE}# Remove a specific domain${NC}"
    echo -e "  $0 ${YELLOW}-c${NC} | ${YELLOW}--clean${NC}                           ${BLUE}# Remove all custom entries${NC}"
    echo -e "  $0 ${YELLOW}-e${NC} | ${YELLOW}--edit${NC} ${YELLOW}<domain>${NC} ${YELLOW}<new_ip>${NC}            ${BLUE}# Edit domain's IP${NC}"
    echo -e "  $0 ${YELLOW}-h${NC} | ${YELLOW}--help${NC}                            ${BLUE}# Show this help${NC}"
    echo ""
    echo -e "${GREEN}EXAMPLES:${NC}"
    echo -e "  ${YELLOW}# Add single domain${NC}"
    echo -e "  $0 10.10.10.50 contoso.htb"
    echo ""
    echo -e "  ${YELLOW}# Add multiple domains to same IP${NC}"
    echo -e "  $0 10.10.10.50 contoso.htb www.contoso.htb admin.contoso.htb"
    echo ""
    echo -e "  ${YELLOW}# Search for a domain${NC}"
    echo -e "  $0 -s contoso.htb"
    echo ""
    echo -e "  ${YELLOW}# Remove specific domain${NC}"
    echo -e "  $0 -r contoso.htb"
    echo ""
    echo -e "  ${YELLOW}# Change domain's IP${NC}"
    echo -e "  $0 -e contoso.htb 10.10.10.60"
    echo ""
    echo -e "  ${YELLOW}# List all custom entries${NC}"
    echo -e "  $0 -l"
    echo ""
    echo -e "  ${YELLOW}# Clean all custom entries${NC}"
    echo -e "  $0 -c"
    echo ""
}

# Create backup if it doesn't exist
create_backup() {
    if [ -e /etc/hosts ]; then
        if [ ! -e /etc/hosts.old ]; then
            cp /etc/hosts /etc/hosts.old
            echo -e "${GREEN}[+]${NC} Backup created: /etc/hosts.old"
        fi
    fi
}

# Initialize # Others section if it doesn't exist
init_hosts_section() {
    if ! grep -q "^# Others" /etc/hosts; then
        echo -e "\n# Others" | tee -a /etc/hosts > /dev/null
    fi
}

# List all custom entries
list_entries() {
    echo -e "\n${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Custom DNS Entries in /etc/hosts:${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"

    if grep -q "^# Others" /etc/hosts; then
        local entries=$(sed -n '/^# Others/,$ p' /etc/hosts | grep -v "^#" | grep -v "^$")
        if [ -z "$entries" ]; then
            echo -e "${YELLOW}[i]${NC} No custom entries found\n"
        else
            echo -e "${BLUE}IP Address${NC}\t\t${BLUE}Domain(s)${NC}"
            echo "$entries" | while IFS= read -r line; do
                local ip=$(echo "$line" | awk '{print $1}')
                local domains=$(echo "$line" | cut -d' ' -f2-)
                echo -e "${GREEN}$ip${NC}\t${YELLOW}$domains${NC}"
            done
            echo ""
        fi
    else
        echo -e "${YELLOW}[i]${NC} No custom entries section found\n"
    fi
}

# Search for a domain
search_domain() {
    local domain=$1
    echo -e "\n${CYAN}Searching for '${domain}'...${NC}\n"

    if grep -qw "$domain" /etc/hosts; then
        local result=$(grep -w "$domain" /etc/hosts)
        local ip=$(echo "$result" | awk '{print $1}')
        echo -e "${GREEN}[+]${NC} Found: ${YELLOW}$domain${NC} → ${GREEN}$ip${NC}\n"
        return 0
    else
        echo -e "${RED}[!]${NC} Domain '${domain}' not found in /etc/hosts\n"
        return 1
    fi
}

# Remove a specific domain
remove_domain() {
    local domain=$1

    if ! grep -qw "$domain" /etc/hosts; then
        echo -e "\n${RED}[!]${NC} Domain '${domain}' not found in /etc/hosts\n"
        return 1
    fi

    create_backup

    # Check if the line has only one domain
    local line=$(grep -w "$domain" /etc/hosts)
    local ip=$(echo "$line" | awk '{print $1}')
    local domain_count=$(echo "$line" | awk '{print NF-1}')

    if [ "$domain_count" -eq 1 ]; then
        # Remove entire line
        sed -i "/\b$domain\b/d" /etc/hosts
        echo -e "\n${GREEN}[+]${NC} Removed '${domain}' (${ip}) from /etc/hosts\n"
    else
        # Remove only the domain from the line
        sed -i "s/\b$domain\b//g" /etc/hosts
        # Clean up extra spaces
        sed -i 's/  */ /g' /etc/hosts
        echo -e "\n${GREEN}[+]${NC} Removed '${domain}' from IP ${ip} in /etc/hosts\n"
    fi
}

# Edit domain's IP
edit_domain() {
    local domain=$1
    local new_ip=$2

    if ! validate_ip "$new_ip"; then
        echo -e "\n${RED}[!]${NC} Invalid IP address format: ${new_ip}\n"
        exit 1
    fi

    if ! grep -qw "$domain" /etc/hosts; then
        echo -e "\n${RED}[!]${NC} Domain '${domain}' not found in /etc/hosts\n"
        return 1
    fi

    create_backup

    # Remove domain from old entry
    local old_line=$(grep -w "$domain" /etc/hosts)
    local old_ip=$(echo "$old_line" | awk '{print $1}')

    # Remove domain from old line
    sed -i "s/\b$domain\b//g" /etc/hosts
    sed -i 's/  */ /g' /etc/hosts
    # Remove empty lines with only IP
    sed -i '/^[0-9.]*[[:space:]]*$/d' /etc/hosts

    # Add domain to new IP
    if grep -q "^$new_ip" /etc/hosts; then
        sed -i "/^$new_ip/ s/$/ $domain/" /etc/hosts
    else
        init_hosts_section
        echo "$new_ip $domain" | tee -a /etc/hosts > /dev/null
    fi

    echo -e "\n${GREEN}[+]${NC} Updated '${domain}': ${old_ip} → ${new_ip}\n"
}

# Clean all custom entries
clean_entries() {
    create_backup
    sed -i '/^# Others/,$d' /etc/hosts
    echo "# Others" | tee -a /etc/hosts > /dev/null
    echo -e "\n${GREEN}[+]${NC} All custom entries have been removed from /etc/hosts\n"
}

# Add domain(s) to IP
add_domains() {
    local ip=$1
    shift
    local domains=("$@")

    if ! validate_ip "$ip"; then
        echo -e "\n${RED}[!]${NC} Invalid IP address format: ${ip}\n"
        exit 1
    fi

    create_backup
    init_hosts_section

    local added_count=0
    local skipped_count=0

    for domain in "${domains[@]}"; do
        # Check if domain already exists
        if grep -qw "$domain" /etc/hosts; then
            echo -e "${YELLOW}[!]${NC} '$domain' already exists in /etc/hosts (skipped)"
            ((skipped_count++))
        elif grep -q "^$ip" /etc/hosts; then
            # Add domain to existing IP entry
            sed -i "/^$ip/ s/$/ $domain/" /etc/hosts
            echo -e "${GREEN}[+]${NC} Added '$domain' to existing IP ${ip}"
            ((added_count++))
        else
            # Add new entry
            echo "$ip $domain" | tee -a /etc/hosts > /dev/null
            echo -e "${GREEN}[+]${NC} Added new entry: ${ip} ${domain}"
            ((added_count++))
        fi
    done

    echo ""
    echo -e "${CYAN}Summary:${NC} ${GREEN}${added_count} added${NC}, ${YELLOW}${skipped_count} skipped${NC}\n"
}

# Main logic
case "$1" in
    -h|--help)
        show_help
        ;;
    -l|--list)
        list_entries
        ;;
    -s|--search)
        if [ -z "$2" ]; then
            echo -e "\n${RED}[!]${NC} Please specify a domain to search\n"
            exit 1
        fi
        search_domain "$2"
        ;;
    -r|--remove)
        if [ -z "$2" ]; then
            echo -e "\n${RED}[!]${NC} Please specify a domain to remove\n"
            exit 1
        fi
        remove_domain "$2"
        ;;
    -c|--clean)
        clean_entries
        ;;
    -e|--edit)
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo -e "\n${RED}[!]${NC} Usage: $0 --edit <domain> <new_ip>\n"
            exit 1
        fi
        edit_domain "$2" "$3"
        ;;
    *)
        if [ $# -lt 2 ]; then
            show_help
            exit 1
        fi

        ip="$1"
        shift
        domains=("$@")
        add_domains "$ip" "${domains[@]}"
        ;;
esac
