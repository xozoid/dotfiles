#!/bin/sh
# requires: git
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd git git

sudo apt install zsh -y

# Make zsh the login shell
ZSH_BIN=$(command -v zsh)
if [ "$(getent passwd "$(id -un)" | cut -d: -f7)" != "$ZSH_BIN" ]; then
  if grep -q "^$(id -un):" /etc/passwd; then
    sudo chsh -s "$ZSH_BIN" "$(id -un)"
  else
    # Domain accounts come from SSSD, not /etc/passwd, so chsh can't change them.
    # IS maintains sssd.conf, so add a conf.d drop-in. override_shell replaces the
    # loginShell AD sends; default_shell would only apply when AD sends none.
    sudo apt install sssd-tools -y
    domain=$(sudo sed -n 's|^\[domain/\(.*\)\]$|\1|p' /etc/sssd/sssd.conf | head -n1)
    conf=/etc/sssd/conf.d/50-dotfiles-shell.conf
    printf '[domain/%s]\noverride_shell = %s\n' "$domain" "$ZSH_BIN" | sudo tee "$conf" >/dev/null
    sudo chmod 600 "$conf"
    # One sudo call: a new one while sssd restarts fails its PAM account check.
    sudo sh -c 'systemctl restart sssd && sss_cache -u "$1"' sh "$(id -un)"
    # Wait for sssd to serve the new shell so later installers can use sudo.
    for _ in $(seq 30); do
      [ "$(getent passwd "$(id -un)" | cut -d: -f7)" = "$ZSH_BIN" ] && break
      sleep 1
    done
  fi
fi

rm -rf $HOME/.oh-my-zsh/custom/themes/powerlevel10k
rm -rf $HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions
rm -rf $HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
rm -rf $HOME/.autoenv
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git $HOME/.oh-my-zsh/custom/themes/powerlevel10k
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git $HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git $HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
git clone --depth=1 https://github.com/hyperupcall/autoenv $HOME/.autoenv
