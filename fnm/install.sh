#!/bin/sh
set -e

# Install fnm
sudo apt install curl -y
curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell

# Run fnm
FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
fi
fnm install --latest
eval "$(fnm env --shell bash)"

# SEL domain: use the Artifactory npm mirror (auth tokens in ~/.npmrc are left alone)
if [ -n "${SEL_AD_DOMAIN:-}" ] && grep -qE "^search .*$SEL_AD_DOMAIN" /etc/resolv.conf; then
  npm config set registry "$SEL_NPM_REGISTRY"
fi

# Install linters
npm install --global eslint prettier prettier-plugin-jinja-template
