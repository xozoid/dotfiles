# matches case insensitive for lowercase
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# pasting with tabs doesn't perform completion
zstyle ':completion:*' insert-tab pending

# gco: complete local branches only, unless the word starts with a remote name (e.g. origin/)
unalias gco 2>/dev/null
gco() { git checkout "$@" }
_gco() {
  local remote
  if [[ $PREFIX == -* ]] || (( ${words[(I)--]} )); then
    words=(git checkout "${(@)words[2,-1]}"); (( CURRENT++ )); service=git
    _git
    return
  fi
  for remote in ${(f)"$(git remote 2>/dev/null)"}; do
    if [[ $PREFIX == $remote/* ]]; then
      compadd -- ${(f)"$(git for-each-ref --format='%(refname:short)' refs/remotes/$remote 2>/dev/null)"}
      return
    fi
  done
  compadd -- ${(f)"$(git for-each-ref --format='%(refname:short)' refs/heads 2>/dev/null)"}
  _files
}
compdef _gco gco
