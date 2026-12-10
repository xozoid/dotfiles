#!/bin/sh
set -e

sudo apt install openssh-server -y
sudo systemctl enable --now ssh
sudo ufw allow ssh
