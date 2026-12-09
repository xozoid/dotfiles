#!/bin/sh
set -e
. "$(dirname "$0")/../script/env.sh"

sudo apt install tig pass git-lfs gh -y

gh_host=github.com
if [ -n "$IS_SEL" ]; then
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
if [ -n "$IS_WSL" ]; then
  # Share credentials with Windows via Git for Windows' GCM. The empty helper
  # clears the Linux GCM path set in ~/.gitconfig.
  win_gcm="/mnt/c/Program Files/Git/mingw64/bin/git-credential-manager.exe"
  if [ ! -x "$win_gcm" ]; then
    echo "Install Git for Windows to provide $win_gcm" >&2
    exit 1
  fi
  local_cfg="$HOME/.gitconfig.local"
  git config --file "$local_cfg" --unset-all credential.helper || true
  git config --file "$local_cfg" --add credential.helper ""
  git config --file "$local_cfg" --add credential.helper "$(echo "$win_gcm" | sed 's/ /\\ /g')"
else
  curl -L https://github.com/git-ecosystem/git-credential-manager/releases/download/v2.3.2/gcm-linux_amd64.2.3.2.deb -o /var/tmp/gcm-linux.deb
  sudo dpkg -i /var/tmp/gcm-linux.deb
  git-credential-manager configure
fi
