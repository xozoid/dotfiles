# Pipe my public key to my clipboard.
pubkey() {
  if command -v clip.exe >/dev/null 2>&1; then
    clip.exe <~/.ssh/id_ed25519.pub
  else
    wl-copy <~/.ssh/id_ed25519.pub
  fi
  echo '=> Public key copied to pasteboard.'
}
