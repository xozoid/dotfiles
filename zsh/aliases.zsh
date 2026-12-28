alias cls='clear' # Good 'ol Clear Screen command
alias less='less -FR' # Quit if one screen, keep colors
alias rc='echo $?' # Exit code of the previous command
alias -g B='; printf "\a"' # Ring terminal bell, e.g.: long-cmd B
alias -g J='| jq' # pretty json
alias -g JL='| jq -C | less' # pretty json
alias -g Gi='| grep -i' # grep case-insensitive
grel() { git commit -a -m "$2" -n && git tag -a "$1" -m "$2"; }
