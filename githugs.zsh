# GITHUGS PROMPT
# Made by githugs
# https://githugs.dev/terminal
#
# A little prompt with a heart that turns red when something breaks
#
# NEON COLORS
# SETTINGS
# GIT
# PROMPT

# ==================== NEON COLORS ====================

# GITHUGS_COLORS=neon uses my exact colors from https://githugs.dev/theme
# This runs before the settings so any color you picked yourself still wins
if [[ ${GITHUGS_COLORS:-} == neon ]]; then
  : "${GITHUGS_FOLDER_COLOR:=#cd9afc}" # Orchid
  : "${GITHUGS_BRANCH_COLOR:=#8af3f2}" # Lagoon
  : "${GITHUGS_MARKS_COLOR:=#ffdf7e}" # Porch light
  : "${GITHUGS_GOOD_COLOR:=#d8f54b}" # Neon
  : "${GITHUGS_BAD_COLOR:=#ff6178}" # Taillight

  # Older terminals only know 256 colors so this picks the closest ones
  if [[ ${COLORTERM:-} != (truecolor|24bit) ]]; then
    zmodload zsh/nearcolor 2>/dev/null
  fi
fi

# ==================== SETTINGS ====================

# Set your own in .zshrc before this one loads. The colors come from your terminal's theme
: "${GITHUGS_HEART:=♡}"
: "${GITHUGS_FOLDERS:=2}"
: "${GITHUGS_FOLDER_COLOR:=magenta}"
: "${GITHUGS_BRANCH_COLOR:=cyan}"
: "${GITHUGS_MARKS_COLOR:=yellow}"
: "${GITHUGS_GOOD_COLOR:=green}"
: "${GITHUGS_BAD_COLOR:=red}"

# ==================== GIT ====================

# Puts your branch and the marks next to it in githugs_git. Empty when you're not in a repo
#   ! changed   + ready to commit   ? new   = conflict   ⇡ to push   ⇣ to pull
githugs_check_git() {
  emulate -L zsh
  typeset -g githugs_git=''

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
  githugs_git="%F{$GITHUGS_BRANCH_COLOR}${branch//\%/%%}%f "
  local marks="$found[conflict]$found[changed]$found[ready]$found[new]$found[ahead]$found[behind]"
  if [[ -n $marks ]]; then
    githugs_git+="%F{$GITHUGS_MARKS_COLOR}$marks%f "
  fi
}

# ==================== PROMPT ====================

setopt prompt_subst
autoload -Uz add-zsh-hook
add-zsh-hook precmd githugs_check_git

PROMPT='%F{$GITHUGS_FOLDER_COLOR}%$GITHUGS_FOLDERS~%f $githugs_git%(?.%F{$GITHUGS_GOOD_COLOR}.%F{$GITHUGS_BAD_COLOR})$GITHUGS_HEART%f '
