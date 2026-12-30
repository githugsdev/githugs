#!/bin/sh
#
# GIT HUG TESTS
# Made by githugs
#
# Breaks git for real in a temporary folder and checks what git hug says
#
#   sh tests/test.sh

here=$(cd "$(dirname "$0")/.." && pwd)
PATH=$here:$PATH
HOME=$(mktemp -d)
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME
export PATH HOME GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0 GIT_EDITOR=true
git config --global user.name Kire
git config --global user.email kire@example.com
git config --global init.defaultBranch main

passed=0
failed=0

# Runs it and looks for the title and the fix. Leave the fix blank if there isn't one
check() {
  title=$1 fix=$2
  shift 2
  output=$(git hug "$@" 2>&1 </dev/null)
  result=$?
  if [ "$#" -gt 0 ] && [ "$result" -eq 0 ]; then
    fail "It worked but it should break" "$@"
    return
  fi
  if ! printf '%s\n' "$output" | grep -qxF "♡ $title"; then
    fail "Wrong title" "$@"
  elif [ -n "$fix" ] && ! printf '%s\n' "$output" | grep -qxF "  $fix"; then
    fail "Wrong fix" "$@"
  else
    passed=$((passed + 1))
  fi
}

fail() {
  failed=$((failed + 1))
  echo "FAILED  $1  git hug $2 $3 $4"
  echo "  wanted $title / $fix"
  printf '%s\n' "$output" | sed 's/^/  | /'
}

# For things only GitHub says. A pretend git says it for us
github_says() {
  title=$1 fix=$2
  pretend=$(mktemp -d)
  printf '%s' "$3" >"$pretend/words"
  printf '#!/bin/sh\nif [ "$1" = push ]; then cat "%s/words" >&2; exit 1; fi\nexec "%s" "$@"\n' "$pretend" "$(command -v git)" >"$pretend/git"
  chmod +x "$pretend/git"
  output=$(PATH=$pretend:$PATH git-hug push 2>&1 </dev/null)
  if printf '%s\n' "$output" | grep -qxF "♡ $title" && printf '%s\n' "$output" | grep -qxF "  ${fix:-}"; then
    passed=$((passed + 1))
  elif [ -z "$fix" ] && printf '%s\n' "$output" | grep -qxF "♡ $title"; then
    passed=$((passed + 1))
  else
    fail "Wrong words" push
  fi
}

save() { echo "$2" >"$1"; git add "$1"; git commit -qm "$1"; }
fresh() { cd "$(mktemp -d)" || exit; git init -q; }

# A repo with a copy online that has one more commit than you do
behind() {
  online=$(mktemp -d)
  other=$(mktemp -d)
  git init -q --bare $online
  fresh
  save a.txt one
  git remote add origin $online
  git push -qu origin main 2>/dev/null
  git clone -q $online $other 2>/dev/null
  (cd "$other" && save "${1:-b.txt}" theirs && git push -q 2>/dev/null)
}

# --- Getting started ---

cd "$(mktemp -d)" || exit
check "This folder isn't a git project" "git init" status
fresh
check "There's no git comit" "git commit -m 'Add hugs'" comit -m "Add hugs"
check "There's no git zzzzzzzz" "git help" zzzzzzzz
check "There aren't any commits here yet" 'git commit --allow-empty -m "Start"' log
touch .git/index.lock; touch x
check "Another git is still working, or one crashed" "rm $PWD/.git/index.lock" add x
rm .git/index.lock

# --- Committing ---

check "You didn't pick any files to commit" "git add ." commit -m x
git add x; git commit -qm x
check "There's nothing new to commit" "" commit -m x
save y y; echo z >y; git add y
mv "$HOME/.gitconfig" "$HOME/away"
git config user.useConfigOnly true
check "Git doesn't know who you are yet" 'git config --global user.email "you@example.com"' commit -m z
mv "$HOME/away" "$HOME/.gitconfig"

# --- Branches ---

fresh; save a.txt one
check "There's no branch called cozy" "git switch -c cozy" switch cozy
check "There's no branch or file called cozy" "git branch --all" checkout cozy
check "Git can't find nope.txt" "git status" add nope.txt
git switch -qc cozy; save b.txt two; git switch -q main
check "You already have a branch called cozy" "git switch cozy" switch -c cozy
check "That branch has work that isn't anywhere else yet" "" branch -d cozy
check "You're on that branch right now" "git switch -" branch -d main

# --- Files in the way ---

echo mine > b.txt
check "You have a new file with the same name as one that's coming in" "git stash --include-untracked" switch cozy
rm b.txt
git switch -q cozy; save a.txt cozy; git switch -q main; echo mine > a.txt
check "You have changes you haven't committed" "git stash" switch cozy
check "You have changes you haven't committed" "git stash" rebase cozy

# --- Merging ---

git checkout -q a.txt; save a.txt main
check "Two people changed the same lines" "git add ." merge cozy
check "Two people changed the same lines" "git add ." commit -m x
git add a.txt
check "You're in the middle of a merge" "git commit --no-edit" merge cozy
git merge --abort
check "Two people changed the same lines" "git add ." rebase cozy
git rebase --abort
fresh; save a.txt one; other=$PWD; fresh; save "b c.txt" two
git remote add origin $other
check "These two projects don't share any history" "git pull origin main --allow-unrelated-histories --no-rebase" pull --no-rebase origin main

# --- Pushing and pulling ---

fresh
check "This project isn't connected to GitHub yet" "git remote add origin https://github.com/YOU/REPO.git" push
git remote add origin $(mktemp -d)
check "There's nothing to push yet" 'git add . && git commit -m "Start"' push -u origin main
check "You already have a remote called origin" "git remote set-url origin https://github.com/a/b.git" remote add origin https://github.com/a/b.git

behind
git switch -qc cozy
check "GitHub doesn't have this branch yet" "git push -u origin cozy" push
check "This branch isn't connected to one on GitHub" "git branch --set-upstream-to=origin/cozy" pull
check "You don't have a branch with that name" "git push -u origin cozy" push origin master
git switch -q main; save c.txt mine
check "GitHub has commits that you don't have yet" "git pull --rebase" push
check "You and GitHub both have new commits" "git pull --rebase" pull
check "You and GitHub both have new commits" "git pull --rebase" pull --ff-only
echo dirty > a.txt
check "You have changes you haven't committed" "git stash" pull --rebase
git checkout -q a.txt; git checkout -q --detach
check "You're looking at an old commit and you're not on a branch" "git switch -c my-work" push
behind a.txt; save a.txt mine
check "Two people changed the same lines" "git add ." pull --rebase

mkdir -p taken; touch taken/file
check "You already have a folder called taken" "cd taken" clone https://github.com/a/taken.git

# --- Things GitHub says ---

github_says "One of your files is too big for GitHub" "git reset --soft origin/main" "remote: error: File big.csv is 120.00 MB; this exceeds GitHub's file size limit of 100.00 MB
remote: error: GH001: Large files detected."
github_says "There's a password or a key in your commits" "" "remote: error: GH013: Repository rule violations found for refs/heads/main.
remote: - Push cannot contain secrets"
fresh; save a.txt one
github_says "You can't push straight to main" "git switch -c my-changes" "remote: error: GH006: Protected branch update failed for refs/heads/main.
 ! [remote rejected] main -> main (protected branch hook declined)"
github_says "GitHub doesn't know this computer's SSH key" "ssh -T git@github.com" "git@github.com: Permission denied (publickey).
fatal: Could not read from remote repository."
github_says "You're not signed in" "gh auth login" "fatal: Authentication failed for 'https://github.com/a/b.git/'"
case $(uname) in Darwin) opener=open ;; *) opener=xdg-open ;; esac
github_says "This repo isn't on GitHub yet" "$opener 'https://github.com/new?owner=a&name=b'" "remote: Repository not found.
fatal: repository 'https://github.com/a/b.git/' not found"
github_says "This repo isn't on GitHub yet" "$opener 'https://github.com/new?owner=githugsdev&name=.github'" "remote: Repository not found.
fatal: repository 'https://github.com/githugsdev/.github.git/' not found"
git remote add origin git@github.com:a/my.site.git
github_says "This repo isn't on GitHub yet" "$opener 'https://github.com/new?owner=a&name=my.site'" "ERROR: Repository not found.
fatal: Could not read from remote repository."
git remote set-url origin https://example.com/a/b.git
github_says "That repo isn't there, or you're not allowed to see it" "git remote -v" "remote: Repository not found.
fatal: repository 'https://example.com/a/b.git/' not found"
git remote remove origin
github_says "You can't reach the internet right now" "" "fatal: unable to access 'https://github.com/a/b.git/': Could not resolve host: github.com"


github_says "This folder belongs to someone else on this computer" "git config --global --add safe.directory /srv/hugs" "fatal: detected dubious ownership in repository at '/srv/hugs'"

# --- How's it going ---

cd "$(mktemp -d)" || exit
check "This folder isn't a git project" "git init"
fresh
check "This project is brand new" ""
echo one >"a b.txt"
check "You changed 1 file" "git add ."
echo two >c.txt
check "You changed 2 files" "git add ."
git add .
check "2 files ready to commit" 'git commit -m "What I did"'
git commit -qm x
check "This project isn't connected to GitHub yet" "git remote add origin https://github.com/YOU/REPO.git"
git checkout -q --detach
check "You're looking at an old commit and you're not on a branch" "git switch -c my-work"

behind
git fetch -q
check "GitHub has 1 commit you don't have" "git pull --rebase"
git pull -q --rebase
check "You're all good" ""
save d.txt mine
check "You have 1 commit that GitHub doesn't have" "git push"
git switch -qc "it's cozy/$(printf 'hi')" 2>/dev/null || git switch -qc cozy
check "GitHub doesn't have this branch yet" "git push -u origin cozy"

# --- Before the first push ---

project=$PWD

# A pretend git that says the repo isn't there
fresh; save a.txt one
git remote add origin https://github.com/githugsdev/.github.git
pretend=$(mktemp -d)
cat >"$pretend/git" <<END
#!/bin/sh
case " \$* " in
  *' push '* | *' ls-remote '*)
    echo "remote: Repository not found." >&2
    echo "fatal: repository 'https://github.com/githugsdev/.github.git/' not found" >&2
    exit 128
    ;;
esac
exec "$(command -v git)" "\$@"
END
chmod +x "$pretend/git"

title="This repo isn't on GitHub yet" fix="$opener 'https://github.com/new?owner=githugsdev&name=.github'"
output=$(PATH=$pretend:$PATH git-hug 2>&1 </dev/null)
printf '%s\n' "$output" | grep -qxF "♡ $title" && printf '%s\n' "$output" | grep -qxF "  $fix" && passed=$((passed + 1)) || fail "Wrong words"

# --- Staying out of the way ---

cd "$project" || exit
git switch -q main
output=$(git hug status --short 2>&1); [ $? -eq 0 ] && [ -z "$output" ] && passed=$((passed + 1)) || fail "Changed something that works" status
output=$(git hug rev-parse --verify nope 2>&1); [ $? -eq 128 ] && ! printf '%s' "$output" | grep -q ♡ && passed=$((passed + 1)) || fail "Made something up" rev-parse
output=$(git hug log -1 --format=%s 2>/dev/null); [ "$output" = d.txt ] && passed=$((passed + 1)) || fail "Lost the answer" log

output=$(git hug switch nope 2>&1); printf '%s' "$output" | grep -q "^fatal: invalid reference: nope" && passed=$((passed + 1)) || fail "Hid what git said" switch

echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
