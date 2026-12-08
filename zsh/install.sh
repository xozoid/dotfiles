#!/bin/sh
set -e

sudo apt install zsh -y

# Make zsh the login shell
ZSH_BIN=$(command -v zsh)
if [ "$(getent passwd "$(id -un)" | cut -d: -f7)" != "$ZSH_BIN" ]; then
  if [ -n "${SEL_AD_DOMAIN:-}" ] && grep -qE "^search .*$SEL_AD_DOMAIN" /etc/resolv.conf; then
    # SEL domain accounts come from SSSD, not /etc/passwd, so chsh can't change them
    sudo apt install sssd-tools -y
    sudo sss_override user-add "$(id -un)" -s "$ZSH_BIN"
    sudo systemctl restart sssd
    sudo sss_cache -u "$(id -un)"
  else
    sudo chsh -s "$ZSH_BIN" "$(id -un)"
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
