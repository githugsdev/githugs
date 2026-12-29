#!/bin/zsh -f
#
# PROMPT TESTS
# Made by githugs
#
# Changes the prompt in a temporary folder and checks what it looks like
#
#   zsh -f tests/prompt.zsh

here=${0:A:h:h}
export HOME=$(mktemp -d) COLORTERM=truecolor TERM=xterm-256color
unset XDG_CONFIG_HOME ZDOTDIR
passed=0
failed=0

# Opens a new terminal, runs something, and looks for text in what it says or in the prompt
check() {
  local wanted=$1 options=$2 commands=$3
  local output=$(zsh -fc "$options
source $here/githugs.zsh
$commands
for hook in \${precmd_functions[@]}; do \$hook; done
\${finish:-true}
print -rP -- \"\$PROMPT\"" 2>&1)

  if [[ $output == *"$wanted"* ]]; then
    (( passed++ ))
  else
    (( failed++ ))
    print -r -- "FAILED  wanted ${(V)wanted} from $commands"
    print -r -- "  | ${(V)output}"
  fi
}

fresh() {
  command rm -rf $HOME/.config $HOME/.zshrc
}

cd $HOME
git init -q -b main project
cd project
print hi >new.txt

# How it starts
check $'\e[35m' '' ''
check $'\e[36mmain' '' ''
check $'\e[33m?' '' ''
check $'\e[32m♡' '' ''
check $'\e[31m♡' '' 'finish=false'

# It changes right away and it's still there in a new terminal
check ★ '' 'githugs heart ★'
check $'\e[32m★' '' ''
check 'project' '' 'githugs folders 1'
check $'\e[35mproject' '' ''
check $'\e[38;2;249;136;205mproject' '' 'githugs folder bubblegum'
check $'\e[38;2;249;136;205mproject' '' ''
check $'\e[38;2;18;52;86mmain' '' "githugs branch '#123456'"

# A new set replaces the folder color from before
check $'\e[38;2;205;154;252mproject' '' 'githugs colors neon'
check $'\e[38;2;138;243;242mmain' '' ''
check $'\e[38;2;255;97;120m★' '' 'finish=false'
check $'\e[34mproject' '' 'githugs folder blue'
check $'\e[38;5;' 'unset COLORTERM' ''
check $'\e[35mproject' '' 'githugs colors terminal'

# Starting over
check $'\e[32m♡' '' 'githugs reset'
check $'\e[32m♡' '' ''

# What you put in .zshrc still works and the command wins over it
fresh
check $'\e[38;2;216;245;75m♡' 'GITHUGS_COLORS=neon' ''
check $'\e[34m' 'GITHUGS_COLORS=neon GITHUGS_FOLDER_COLOR=blue' ''
check $'\e[38;2;205;154;252m' '' 'GITHUGS_COLORS=neon'
check ☆ 'GITHUGS_HEART=★' 'githugs heart ☆'
check ☆ 'GITHUGS_HEART=★' ''
print 'GITHUGS_HEART=★' >$HOME/.zshrc
check 'Your .zshrc has settings too' '' 'githugs reset'

# Things that shouldn't break it
fresh
check 'Give me a heart' '' 'githugs heart'
check 'Give me a number' '' 'githugs folders blue'
check 'Give me a color' '' 'githugs folder pinkish'
check 'Pick neon or terminal' '' 'githugs colors loud'
check "I don't know hart" '' 'githugs hart'
check $'\e[32m♡' '' ''
check "it's %F \$(date)" '' "githugs heart \"it's %F \\\$(date)\""
check "it's %F \$(date)" '' ''
fresh
check $'\e[38;2;205;154;252m' 'setopt nounset extended_glob glob_subst no_clobber' 'githugs heart ★; githugs colors neon'
check '★' 'setopt nounset ksh_arrays sh_word_split' ''
check orchid '' 'githugs'
check bubblegum '' 'githugs help'
fresh
print hi >$HOME/.config
check "I can't save" '' 'githugs heart ★'

print "$passed passed, $failed failed"
(( ! failed ))
