#!/bin/sh
#
# GIT BYE TESTS
# Made by githugs
#
# Makes pretend projects in a temporary folder and checks what git bye says
#
#   sh tests/bye.sh

here=$(cd "$(dirname "$0")/.." && pwd)
PATH=$here:$PATH
HOME=$(mktemp -d)
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME
export PATH HOME GIT_CONFIG_NOSYSTEM=1
git config --global user.name Kire
git config --global user.email kire@example.com
git config --global init.defaultBranch main

passed=0
failed=0

# Runs it and looks for a line. Extra spaces don't count
says() {
  output=$(git bye 2>&1 | tr -s ' ')
  if printf '%s\n' "$output" | grep -qF -- "$1"; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    echo "FAILED  wanted $1"
    printf '%s\n' "$output" | sed 's/^/  | /'
  fi
}

never_says() {
  if git bye 2>&1 | grep -qF -- "$1"; then
    failed=$((failed + 1))
    echo "FAILED  didn't want $1"
  else
    passed=$((passed + 1))
  fi
}

ends_with() {
  git bye >/dev/null 2>&1
  result=$?
  if [ "$result" -eq "$1" ]; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    echo "FAILED  ended with $result and not $1"
  fi
}

# A project with one commit that's online
project() {
  git init -q --bare "$HOME/online/$1"
  git init -q "$HOME/Developer/$1"
  cd "$HOME/Developer/$1" || exit
  git remote add origin "$HOME/online/$1"
  save one.txt
  git push -q -u origin main 2>/dev/null
}

save() { echo hi >"$1"; git add "$1"; git commit -qm "$1"; }

says "I can't find $HOME/Developer"
ends_with 2

mkdir "$HOME/Developer"
says "Everything is pushed"

project clean
says "♡ Everything is pushed. Bye!!"
ends_with 0

project links
echo hi >two.txt
echo more >>one.txt
says "links 2 to commit"
never_says clean
ends_with 1

project search
save two.txt
says "search 1 to push"

# Counts branches you never pushed even when you're on a different one
project dig
git switch -qc cozy
save two.txt
save three.txt
git switch -q main
says "dig 2 to push"

project goose
save two.txt
echo hi >three.txt
says "goose 1 to commit 1 to push"

project "two words"
echo hi >two.txt
says "two words 1 to commit"

# Not online and one that's brand new
git init -q "$HOME/Developer/hq" && cd "$HOME/Developer/hq" && save one.txt
says "Only on this computer: hq"
git init -q "$HOME/Developer/new"
says "Only on this computer: hq new"

# Folders it leaves alone
git init -q "$HOME/Developer/_old" && echo hi >"$HOME/Developer/_old/a"
git init -q "$HOME/Developer/links/node_modules/thing" && echo hi >"$HOME/Developer/links/node_modules/thing/a"
never_says _old
never_says thing

# A different folder
mkdir "$HOME/Code" && git init -q "$HOME/Code/zine" && echo hi >"$HOME/Code/zine/a"
git config --global bye.folder "$HOME/Code"
says "zine 1 to commit"

echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
