#!/bin/sh
set -e

# On WSL, attach the YubiKey with usbipd (usbipd attach --wsl --busid <id>)
# FIDO udev rules come from systemd's 60-fido-id.rules (libu2f-udev is gone in 26.04)
sudo apt install scdaemon pcscd libccid pcsc-tools yubikey-manager -y

sudo systemctl enable --now pcscd.socket

# polkit only lets "active" local sessions use pcscd; WSL and SSH shells aren't
sudo tee /etc/polkit-1/rules.d/50-dotfiles-pcscd.rules >/dev/null <<EOF
polkit.addRule(function (action, subject) {
  if ((action.id == "org.debian.pcsc-lite.access_pcsc" ||
       action.id == "org.debian.pcsc-lite.access_card") &&
      subject.user == "$(id -un)") {
    return polkit.Result.YES;
  }
});
EOF

# gpg's built-in CCID driver and pcscd fight over the reader, so route gpg through pcscd
mkdir -p "$HOME/.gnupg"
chmod 700 "$HOME/.gnupg"
grep -qxF 'disable-ccid' "$HOME/.gnupg/scdaemon.conf" 2>/dev/null ||
  echo 'disable-ccid' >>"$HOME/.gnupg/scdaemon.conf"

gpgconf --kill scdaemon gpg-agent

# Public key, trusted ultimately; the secret part lives on a smartcard
KEY_URL=https://github.com/xozoid.gpg
key=$(mktemp)
curl -fsSL "$KEY_URL" -o "$key"
gpg --batch --import "$key"
fpr=$(gpg --with-colons --import-options show-only --import "$key" | awk -F: '$1 == "fpr" {print $10; exit}')
rm -f "$key"
echo "$fpr:6:" | gpg --batch --import-ownertrust

# With the card inserted, --card-status creates stubs that point the secret keys at it
if gpg --card-status >/dev/null 2>&1; then
  gpg --list-secret-keys "$fpr"
else
  echo "Insert the smartcard and run 'gpg --card-status' to link the secret keys"
fi
