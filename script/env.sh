# Platform detection shared by installers, script/*, bin/* and ~/.exports.
# Source it, don't run it. Exports:
#   IS_WSL=1  running under WSL
#   IS_SEL=1  on the SEL network (needs SEL_AD_DOMAIN from ~/.localrc)
# Each is empty otherwise, so test with [ -n "$IS_WSL" ].

if [ -f "$HOME/.localrc" ]; then
  . "$HOME/.localrc"
fi

# Reuse values exported by a parent (e.g. ~/.exports or script/install).
# Empty still counts as set: it means the check already ran and was false.
if [ -z "${IS_WSL+x}" ]; then
  IS_WSL=
  if grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
    IS_WSL=1
  fi
fi

if [ -z "${IS_SEL+x}" ]; then
  IS_SEL=
  if [ -n "${SEL_AD_DOMAIN:-}" ] && grep -qE "^search .*$SEL_AD_DOMAIN" /etc/resolv.conf 2>/dev/null; then
    IS_SEL=1
  fi
fi

export IS_WSL IS_SEL
