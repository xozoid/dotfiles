alias gG='git grep'
alias glG='git log --grep'
alias gdh='git diff HEAD'
alias gdhs='git diff HEAD --stat'
alias gdm='git diff $(git_main_branch)'
alias gdms='git diff $(git_main_branch) --stat'
alias gsha='git rev-parse HEAD'
alias gundo='git reset --soft HEAD^'
alias gsnut='git status --short --untracked-files=no'

# List git-tracked files longer than N lines (default 500), longest first
gfl() {
    git ls-files -z | xargs -0 wc -l 2>/dev/null |
        awk -v n="${1:-500}" '$2 != "total" && $1 > n' |
        sort -rn
}

gppr() {
    local branch
    branch=$(git branch --show-current) || return

    [[ -n "$branch" && "$branch" != "main" ]] || return 1

    # Verify the current branch has a merged PR
    [[ "$(gh pr view "$branch" --json state --jq '.state')" == "MERGED" ]] || {
        echo "Branch '$branch' has no merged PR"
        return 1
    }

    git fetch --all --prune &&
    git switch main &&
    git pull --ff-only &&
    git branch -D "$branch"
}
