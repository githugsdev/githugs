# BOOP
# Made by githugs
# https://githugs.dev/boop
#
# A little prompt with a heart that turns red when something breaks
#
# SETTINGS
# GIT
# PROMPT

# ==================== SETTINGS ====================

# Set your own in .zshrc before this one loads. The colors come from your terminal's theme
: ${BOOP_HEART:=♡}
: ${BOOP_FOLDERS:=2}
: ${BOOP_FOLDER_COLOR:=magenta}
: ${BOOP_BRANCH_COLOR:=cyan}
: ${BOOP_MARKS_COLOR:=yellow}
: ${BOOP_GOOD_COLOR:=green}
: ${BOOP_BAD_COLOR:=red}

# ==================== GIT ====================

# Puts your branch and the marks next to it in boop_git. Empty when you're not in a repo
#   ! changed   + ready to commit   ? new   = conflict   ⇡ to push   ⇣ to pull
boop_check_git() {
  emulate -L zsh
  typeset -g boop_git=''

  local line branch commit
  local -A found

  for line in ${(f)"$(command git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null)"}; do
    case $line in
      '# branch.oid '*) commit=${line#\# branch.oid } ;;
      '# branch.head '*) branch=${line#\# branch.head } ;;
      '# branch.ab '*)
        [[ $line == *' +0 '* ]] || found[ahead]=⇡
        [[ $line == *' -0' ]] || found[behind]=⇣
        ;;
      'u '*) found[conflict]== ;;
      '? '*) found[new]=\? ;;
      [12]' '*)
        [[ $line[3] == . ]] || found[ready]=+
        [[ $line[4] == . ]] || found[changed]=!
        ;;
    esac
  done

  [[ -n $branch ]] || return
  if [[ $branch == '(detached)' ]]; then
    branch=${commit[1,7]}
  fi

  # A percent sign means something in a prompt so it gets doubled
  boop_git="%F{$BOOP_BRANCH_COLOR}${branch//\%/%%}%f "
  local marks="$found[conflict]$found[changed]$found[ready]$found[new]$found[ahead]$found[behind]"
  if [[ -n $marks ]]; then
    boop_git+="%F{$BOOP_MARKS_COLOR}$marks%f "
  fi
}

# ==================== PROMPT ====================

setopt prompt_subst
autoload -Uz add-zsh-hook
add-zsh-hook precmd boop_check_git

PROMPT='%F{$BOOP_FOLDER_COLOR}%$BOOP_FOLDERS~%f $boop_git%(?.%F{$BOOP_GOOD_COLOR}.%F{$BOOP_BAD_COLOR})$BOOP_HEART%f '
