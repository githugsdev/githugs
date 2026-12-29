# GITHUGS PROMPT
# Made by githugs
# https://githugs.dev/terminal
#
# A little prompt with a heart that turns red when something breaks
#
# SETTINGS
# COLORS
# GIT
# PROMPT
# COMMAND

# ==================== SETTINGS ====================

# The githugs command saves what you pick in this file. It wins over your .zshrc
typeset -g githugs_saved=${XDG_CONFIG_HOME:-$HOME/.config}/githugs/settings.zsh
if [[ -r $githugs_saved ]]; then
  source $githugs_saved
fi

: "${GITHUGS_HEART:=♡}"
: "${GITHUGS_FOLDERS:=2}"

# ==================== COLORS ====================

# My color names from https://githugs.dev/theme
typeset -gA githugs_palette=(
  neon '#d8f54b'
  orchid '#cd9afc'
  bubblegum '#f988cd'
  lagoon '#8af3f2'
  ember '#ff9e4f'
  mint '#5fe0b0'
  skyline '#6fb1ff'
  porch-light '#ffdf7e'
  taillight '#ff6178'
)

# These come from your terminal's theme
typeset -ga githugs_plain_colors=(black red green yellow blue magenta cyan white)

# Puts the color for each part in githugs_colors. A color you picked wins over the set
githugs_pick_colors() {
  emulate -L zsh
  typeset -gA githugs_colors

  if [[ ${GITHUGS_COLORS:-} == neon ]]; then
    githugs_colors=(folder orchid branch lagoon marks porch-light good neon bad taillight)
  else
    githugs_colors=(folder magenta branch cyan marks yellow good green bad red)
  fi

  local part setting color
  for part in ${(k)githugs_colors}; do
    setting=GITHUGS_${(U)part}_COLOR
    color=${(P)setting:-$githugs_colors[$part]}
    githugs_colors[$part]=${githugs_palette[$color]:-$color}
  done

  # Older terminals only know 256 colors so this picks the closest ones
  if [[ "$githugs_colors" == *\#* && ${COLORTERM:-} != (truecolor|24bit) ]]; then
    zmodload zsh/nearcolor 2>/dev/null
  fi
}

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
  githugs_git="%F{$githugs_colors[branch]}${branch//\%/%%}%f "
  local marks="$found[conflict]$found[changed]$found[ready]$found[new]$found[ahead]$found[behind]"
  if [[ -n $marks ]]; then
    githugs_git+="%F{$githugs_colors[marks]}$marks%f "
  fi
}

# ==================== PROMPT ====================

setopt prompt_subst
autoload -Uz add-zsh-hook
add-zsh-hook precmd githugs_pick_colors
add-zsh-hook precmd githugs_check_git

PROMPT='%F{${githugs_colors[folder]}}%${GITHUGS_FOLDERS}~%f ${githugs_git}%(?.%F{${githugs_colors[good]}}.%F{${githugs_colors[bad]}})${GITHUGS_HEART//\%/%%}%f '

# ==================== COMMAND ====================

# Change the prompt without opening your .zshrc
#   githugs heart ★
githugs() {
  emulate -L zsh
  local choice=${1:-}
  local value="${@[2,-1]}"

  case $choice in
    '') githugs_show ;;
    help | -h | --help) githugs_help ;;
    reset) githugs_reset ;;
    heart | folders | colors | folder | branch | marks | good | bad)
      githugs_check $choice "$value" || return
      githugs_change $choice "$value" || return
      print -r -- "♡ Saved"
      ;;
    *)
      print -ru2 -- "I don't know $choice. Try githugs help"
      return 1
      ;;
  esac
}

# Says what's wrong when a setting won't work
githugs_check() {
  emulate -L zsh
  setopt extended_glob
  local choice=$1 value=$2 problem=''

  case $choice in
    heart)
      [[ -n $value ]] || problem="Give me a heart like githugs heart ★"
      ;;
    folders)
      [[ $value == [0-9] ]] || problem="Give me a number like githugs folders 1. For the color use githugs folder"
      ;;
    colors)
      [[ $value == (neon|terminal) ]] || problem="Pick neon or terminal like githugs colors neon"
      ;;
    *)
      if [[ $value != \#[[:xdigit:]](#c6) ]] && (( ! ${+githugs_palette[$value]} && ! ${githugs_plain_colors[(Ie)$value]} )); then
        problem="Give me a color like githugs $choice bubblegum. See them all with githugs help"
      fi
      ;;
  esac

  if [[ -n $problem ]]; then
    print -ru2 -- $problem
    return 1
  fi
}

githugs_change() {
  emulate -L zsh
  local choice=$1 value=$2 part

  case $choice in
    heart | folders) githugs_save GITHUGS_${(U)choice} "$value" ;;
    colors)
      githugs_save GITHUGS_COLORS $value || return
      # A new set replaces the colors you picked before
      for part in folder branch marks good bad; do
        githugs_save GITHUGS_${(U)part}_COLOR '' || return
      done
      ;;
    *) githugs_save GITHUGS_${(U)choice}_COLOR $value ;;
  esac
}

# Changes it now and remembers it for next time
githugs_save() {
  emulate -L zsh
  local setting=$1 value=$2
  local -a lines

  if [[ -r $githugs_saved ]]; then
    lines=(${(f)"$(<$githugs_saved)"})
  fi
  lines=(${lines:#$setting=*} "$setting=${(qq)value}")

  if ! { command mkdir -p ${githugs_saved:h} && print -rl -- $lines >| $githugs_saved } 2>/dev/null; then
    print -ru2 -- "I can't save to $githugs_saved"
    return 1
  fi
  typeset -g $setting=$value
}

githugs_reset() {
  emulate -L zsh
  command rm -f $githugs_saved || return
  unset GITHUGS_COLORS GITHUGS_{FOLDER,BRANCH,MARKS,GOOD,BAD}_COLOR
  typeset -g GITHUGS_HEART=♡ GITHUGS_FOLDERS=2
  print -r -- "♡ Back to how it started"

  if command grep -qs '^ *GITHUGS_' ${ZDOTDIR:-$HOME}/.zshrc; then
    print -r -- "  Your .zshrc has settings too. Those come back when you open a new terminal"
  fi
}

# What you have right now
githugs_show() {
  emulate -L zsh
  githugs_pick_colors
  local part name

  print -r -- "♡ Your prompt"
  print
  print -r -- "  heart    $GITHUGS_HEART"
  print -r -- "  folders  $GITHUGS_FOLDERS"
  print -r -- "  colors   ${GITHUGS_COLORS:-terminal}"
  for part in folder branch marks good bad; do
    # Shows my name for it if it has one
    name=${(k)githugs_palette[(r)$githugs_colors[$part]]}
    print -P -- "  ${(r:7:)part}  %F{$githugs_colors[$part]}${name:-$githugs_colors[$part]}%f"
  done
  print
  print -r -- "  Change something with githugs help"
}

githugs_help() {
  emulate -L zsh
  local name

  print -r -- "♡ Make your prompt yours

  githugs heart ★          Any character or emoji
  githugs folders 1        How many folders to show. 0 is all of them
  githugs colors neon      My colors. Use terminal for your terminal's theme
  githugs folder orchid    Pick a color for folder, branch, marks, good, or bad
  githugs reset            Start over
  githugs                  See what you have now
"
  print -r -- "  Colors"
  for name in ${(ko)githugs_palette} $githugs_plain_colors; do
    print -P -- "  %F{${githugs_palette[$name]:-$name}}$name%f"
  done
  print -r -- "  Or your own like '#ff9e4f'. It needs the quotes"
}
