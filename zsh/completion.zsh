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

# Complete origin's remote-tracking branches without the remote prefix.
unalias gpod 2>/dev/null
gpod() { git push origin --delete "$@" }
_gpod() {
  local branch
  local -a branches
  for branch in ${(f)"$(git for-each-ref --format='%(if)%(symref)%(then)%(else)%(refname:lstrip=3)%(end)' refs/remotes/origin/ 2>/dev/null)"}; do
    [[ -n $branch ]] && branches+=("$branch")
  done
  compadd -- "${branches[@]}"
}
compdef _gpod gpod

unalias gcO 2>/dev/null
gcO() {
  local arg remote local_branch
  local -a checkout_args
  local track=1
  local arg_index=1

  checkout_args=("$@")
  for arg in "$@"; do
    [[ "$arg" == -- ]] && break
    case "$arg" in
      -b|--branch|-B|--orphan) track=0 ;;
    esac
  done
  if (( ! track )); then
    command git checkout "$@"
    return $?
  fi

  # NOTE: Rewrite full remote refs to keep checkout on a local branch.
  for arg in "$@"; do
    [[ "$arg" == -- ]] && break
    if [[ "$arg" != -* ]]; then
      for remote in ${(f)"$(git remote 2>/dev/null)"}; do
        [[ "$arg" == "$remote/"* ]] || continue
        [[ "$arg" == "$remote/HEAD" ]] && continue
        git show-ref --verify --quiet "refs/remotes/$arg" || continue

        local_branch="${arg#"$remote"/}"
        if git show-ref --verify --quiet "refs/heads/$local_branch"; then
          checkout_args[$arg_index]="$local_branch"
        else
          checkout_args=("--track" "${checkout_args[@]}")
        fi
        command git checkout "${checkout_args[@]}"
        return $?
      done
    fi
    (( arg_index++ ))
  done

  command git checkout "$@"
}

_gcO() {
  if [[ $PREFIX == -* ]] || (( ${words[(I)--]} )); then
    words=(git checkout "${(@)words[2,-1]}")
    (( CURRENT++ ))
    service=git
    _git
    return
  fi

  local remote branch
  local -U branches
  branches=()
  for remote in ${(f)"$(git remote 2>/dev/null)"}; do
    for branch in ${(f)"$(git for-each-ref --format='%(refname:short)' "refs/remotes/$remote" 2>/dev/null)"}; do
      [[ "$branch" == "$remote/HEAD" ]] && continue
      [[ "$branch" == */HEAD ]] && continue
      branches+=("${branch#"$remote"/}")
    done
  done
  compadd -- "${branches[@]}"
}
compdef _gcO gcO
