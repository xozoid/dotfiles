#!/bin/sh
set -e

sudo apt install tig pass git-lfs gh -y

gh_host=github.com
if [ -n "${SEL_AD_DOMAIN:-}" ] && grep -qE "^search .*$SEL_AD_DOMAIN" /etc/resolv.conf; then
  gh_host="$SEL_GHE_HOST"
fi
if ! gh auth status --hostname "$gh_host" >/dev/null 2>&1; then
  # Non-interactive web login skips Git credential helper setup.
  gh auth login --hostname "$gh_host" --web </dev/null
fi

git lfs install

# Update submodules
git submodule update --init --recursive

# Install credential manager
curl -L https://github.com/git-ecosystem/git-credential-manager/releases/download/v2.3.2/gcm-linux_amd64.2.3.2.deb -o /var/tmp/gcm-linux.deb
sudo dpkg -i /var/tmp/gcm-linux.deb
git-credential-manager configure
