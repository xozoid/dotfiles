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

prepend_path() {
  case ":${PATH:-}:" in
    *":$1:"*) ;;
    *) PATH="$1${PATH:+:$PATH}" ;;
  esac
}

# Make tools installed by earlier topics available to later installers.
prepend_path "$HOME/.local/bin"
prepend_path "$HOME/.cargo/bin"
prepend_path "$HOME/go/bin"
prepend_path "/usr/local/go/bin"
prepend_path "$HOME/.local/share/fnm"
export PATH

require_cmd() {
  required_command=$1
  required_topic=$2
  if ! command -v "$required_command" >/dev/null 2>&1; then
    installer_topic=${INSTALLER_TOPIC:-${0%/install.sh}}
    installer_topic=${installer_topic##*/}
    printf '%s: %s not found. Run %s/install.sh first.\n' \
      "$installer_topic" "$required_command" "$required_topic" >&2
    exit 1
  fi
}
