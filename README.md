# githugs

Two little things for your terminal. One is a zsh prompt with a heart that turns red when something breaks. The other is `git hug` for when git yells at you.

```
hugs/public main !+ ♡
```

See it at [githugs.dev/terminal](https://githugs.dev/terminal).

## Get it

With [Homebrew](https://brew.sh):

```
brew install githugsdev/tap/githugs
echo "source $(brew --prefix)/share/githugs/githugs.zsh" >> ~/.zshrc
exec zsh
```

Your regular font works. If you use Oh My Zsh or another prompt then make sure the githugs line is the last one in your `~/.zshrc`.

If you only want `git hug` then skip the last two lines. It works in any shell.

## The prompt

| Mark | What it means |
| --- | --- |
| `!` | You changed a file |
| `+` | A file is ready to commit |
| `?` | A file is new and git isn't watching it yet |
| `=` | Two people changed the same lines |
| `⇡` | You have commits to push |
| `⇣` | There are commits to pull |

### Make it yours

Put any of these in your `~/.zshrc` above the line that loads githugs:

```
GITHUGS_HEART="★"
GITHUGS_FOLDERS=1
GITHUGS_FOLDER_COLOR=blue
GITHUGS_BRANCH_COLOR=magenta
GITHUGS_MARKS_COLOR=yellow
GITHUGS_GOOD_COLOR=green
GITHUGS_BAD_COLOR=red
```

The colors come from your terminal's theme. Mine is [GitHugs theme](https://githugs.dev/theme).

## git hug

![Typing git hug in a terminal. It says you changed 1 file and offers to run git add. Then git hug push fails, it explains why, and fixes it.](demo.gif)

Type this when you're not sure what to do next. It looks at your project and picks one thing:

```
git hug
```

Put `hug` in front of any git command and it'll help if it breaks:

```
git hug push
```

It asks before it runs anything. Pressing enter means no.

### Get a hug every time

Add this to your `~/.zshrc` or `~/.bashrc` and you can keep typing regular git commands. It explains the errors and skips the question.

```
git() { HUG_ASK=no command git hug "$@"; }
```

Plain `git` by itself does the same thing as `git hug` after this.

### Change the heart

```
git config --global hug.heart "★"
```

The colors come from your terminal's theme.

### Add an error

Send me the errors that drive you up a wall. Every one looks like this:

```sh
*'has no upstream branch'*)
  explain "GitHub doesn't have this branch yet" "This sends it up and connects them. You only do it once for each branch." \
    "git push -u $remote $(quote "$branch")" yes
  ;;
```

First is what happened, then why, and then the fix. The `yes` means it's safe to offer to run it. Add a test in `tests/test.sh` and run it:

```
sh tests/test.sh
```

The tests break git for real in a temporary folder so your stuff is safe.

It only knows git's English messages for now.

## Take it off

Delete the githugs line from your `~/.zshrc` and run `brew uninstall githugs`.

## Support my projects

If you like it you can [support me on Ko-fi](https://ko-fi.com/githugs).

## License

[MIT](LICENSE). Use it, change it, and share it.
