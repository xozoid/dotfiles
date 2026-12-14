#!/bin/sh
set -e

sudo apt install openssh-server -y
sudo systemctl enable --now ssh
sudo ufw allow ssh

echo "AllowTcpForwarding yes" | sudo tee /etc/ssh/sshd_config.d/10-tcp-forwarding.conf >/dev/null
sudo sshd -t
sudo systemctl reload ssh
