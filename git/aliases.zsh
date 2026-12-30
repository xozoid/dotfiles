alias gG='git grep'
alias glG='git log --grep'
alias gdh='git diff HEAD'
alias gdhs='git diff HEAD --stat'
alias gdm='git diff $(git_main_branch)'
alias gdms='git diff $(git_main_branch) --stat'
alias gsha='git rev-parse HEAD'
alias gundo='git reset --soft HEAD^'
alias gsnut='git status --short --untracked-files=no'

# Stage deleted files; skip git add when there are none.
unalias gad 2>/dev/null
gad() {
    local -a files
    files=("${(@f)$(git ls-files --deleted)}")
    (( ${#files} )) || return 0
    git add -- "${files[@]}"
}

# Per-repo override: git config dotfiles.mainBranch <name>
if (( ! $+functions[_omz_git_main_branch] )); then
  functions -c git_main_branch _omz_git_main_branch
  git_main_branch() {
    local branch
    branch=$(command git config --get dotfiles.mainBranch 2>/dev/null)
    if [[ -n $branch ]]; then
      echo $branch
      return 0
    fi
    _omz_git_main_branch
  }
fi

# Diff the current branch from its fork point on the main branch.
unalias gdf 2>/dev/null
unalias gdfs 2>/dev/null
gdf() {
    local base base_ref upstream fork_point

    base=$(git_main_branch) || return
    base_ref="$base"
    upstream=$(git rev-parse --abbrev-ref --symbolic-full-name "${base}@{upstream}" 2>/dev/null) &&
        base_ref="$upstream"
    if [[ "$base_ref" == "$base" ]] && git rev-parse --verify --quiet "refs/remotes/origin/$base^{commit}" >/dev/null; then
        base_ref="origin/$base"
    fi

    fork_point=$(git merge-base --fork-point "$base_ref" HEAD 2>/dev/null)
    if [[ -z "$fork_point" ]]; then
        fork_point=$(git merge-base "$base_ref" HEAD) || return
    fi
    git diff "$fork_point" "$@"
}
gdfs() {
    gdf --stat "$@"
}

# Delete every local branch except the current branch; use -n to preview.
gbDo() {
    local current branch dry_run=0 result=0

    if [[ "$1" == "-n" && $# == 1 ]]; then
        dry_run=1
    elif [[ $# -gt 0 ]]; then
        print -u2 -- "Usage: gbDo [-n]"
        return 2
    fi

    current=$(git branch --show-current) || return
    [[ -n "$current" ]] || {
        print -u2 -- "Refusing to delete branches from a detached HEAD"
        return 1
    }

    while IFS= read -r branch; do
        [[ "$branch" == "$current" ]] && continue
        if (( dry_run )); then
            print -- "Would delete '$branch'"
        elif ! git branch -D -- "$branch"; then
            result=1
        fi
    done < <(git for-each-ref --format='%(refname:short)' refs/heads)

    return $result
}

# Delete only branches already represented by the main branch, including squash merges.
# Replaces oh-my-zsh's `gbd` alias, which must be removed before this definition parses.
unalias gbd 2>/dev/null
unalias gbda 2>/dev/null
alias gbda='gbd -a'
gbd() {
    local dry_run=0 all=0 base base_ref upstream current branch merge_base temp_commit cherry_result result=0
    local -a branches

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -n) dry_run=1; shift ;;
            -a) all=1; shift ;;
            --) shift; break ;;
            -*) print -u2 -- "Usage: gbd [-n] [-a] [branch ...]"; return 2 ;;
            *) break ;;
        esac
    done

    base=$(git_main_branch) || return
    base_ref="$base"
    upstream=$(git rev-parse --abbrev-ref --symbolic-full-name "${base}@{upstream}" 2>/dev/null) &&
        base_ref="$upstream"
    if [[ "$base_ref" == "$base" ]] && git rev-parse --verify --quiet "refs/remotes/origin/$base^{commit}" >/dev/null; then
        base_ref="origin/$base"
    fi
    current=$(git branch --show-current) || return
    [[ -n "$current" ]] || {
        print -u2 -- "Refusing to delete branches from a detached HEAD"
        return 1
    }

    if (( all )); then
        [[ $# == 0 ]] || {
            print -u2 -- "Usage: gbd [-n] [-a] [branch ...]"
            return 2
        }
        branches=("${(@f)$(git for-each-ref --format='%(refname:short)' refs/heads)}")
    else
        [[ $# -gt 0 ]] || {
            print -u2 -- "Usage: gbd [-n] [-a] [branch ...]"
            return 2
        }
        branches=("$@")
    fi

    for branch in $branches; do
        if (( all )) && [[ "$branch" == "$current" || "$branch" == "$base" ]]; then
            continue
        fi
        if [[ "$branch" == "$current" || "$branch" == "$base" ]]; then
            print -u2 -- "Refusing to delete protected branch '$branch'"
            result=1
            continue
        fi
        if ! git show-ref --verify --quiet "refs/heads/$branch"; then
            print -u2 -- "Refusing to delete '$branch': no such local branch"
            result=1
            continue
        fi

        if git merge-base --is-ancestor "$branch" "$base_ref"; then
            cherry_result="-"
        else
            merge_base=$(git merge-base "$base_ref" "$branch") || {
                print -u2 -- "Refusing to delete '$branch': cannot find a merge base with '$base_ref'"
                result=1
                continue
            }
            temp_commit=$(git commit-tree --no-gpg-sign "$branch^{tree}" -p "$merge_base" -m _ 2>/dev/null) || {
                print -u2 -- "Refusing to delete '$branch': cannot compare its changes with '$base_ref'"
                result=1
                continue
            }
            cherry_result=$(git cherry "$base_ref" "$temp_commit" 2>/dev/null)
        fi

        if [[ "$cherry_result" == -* ]]; then
            if (( dry_run )); then
                print -- "Would delete '$branch' (changes are in '$base_ref')"
            elif ! git branch -D -- "$branch"; then
                result=1
            fi
        else
            print -u2 -- "Refusing to delete '$branch': changes are not in '$base_ref'"
            result=1
        fi
    done

    return $result
}

# List git-tracked files longer than N lines (default 500), longest first
gfl() {
    git ls-files -z | xargs -0 wc -l 2>/dev/null |
        awk -v n="${1:-500}" '$2 != "total" && $1 > n' |
        sort -rn
}

gppr() {
    local branch main
    branch=$(git branch --show-current) || return
    main=$(git_main_branch) || return

    [[ -n "$branch" && "$branch" != "$main" ]] || return 1

    # Verify the current branch has a merged PR
    [[ "$(gh pr view "$branch" --json state --jq '.state')" == "MERGED" ]] || {
        echo "Branch '$branch' has no merged PR"
        return 1
    }

    git fetch --all --prune || return

    # the main branch may be checked out in another worktree; detach at origin/$main then
    if git worktree list --porcelain | grep -qx "branch refs/heads/$main"; then
        git switch --detach "origin/$main"
    else
        git switch "$main" && git pull --ff-only
    fi &&
    git branch -D "$branch"
}
