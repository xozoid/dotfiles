#!/bin/sh
set -e

# Exact argument lists only: sudoers matches them literally, so no wildcards
# that could be abused (apt install, systemctl with a pager, shells, editors).
user=$(id -un)

# adm can read the system journal without sudo
sudo usermod -aG adm "$user"

tmp=$(mktemp)
cat > "$tmp" <<RULES
$user ALL=(root) NOPASSWD: /usr/bin/apt update, /usr/bin/apt-get update, /usr/sbin/sshd -t, /usr/bin/systemctl reload ssh, /usr/bin/systemctl status dnsmasq, /usr/bin/systemctl start dnsmasq, /usr/bin/systemctl restart dnsmasq, /usr/sbin/ufw status
RULES

sudo visudo -cf "$tmp"
sudo install -m 0440 -o root -g root "$tmp" /etc/sudoers.d/dotfiles-safe-commands
rm -f "$tmp"
