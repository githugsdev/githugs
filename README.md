# Boop

A little prompt for zsh. The heart at the end is green when your last command worked and red when it didn't.

```
hugs/public main !+ ♡
```

See it at [githugs.dev/boop](https://githugs.dev/boop).

## Get it

You already have zsh if you're on a Mac.

```
curl -fsSL https://githugs.dev/boop/boop.zsh -o ~/.boop.zsh
echo 'source ~/.boop.zsh' >> ~/.zshrc
exec zsh
```

Or with [Homebrew](https://brew.sh):

```
brew install githugsdev/tap/boop
echo "source $(brew --prefix)/share/boop/boop.zsh" >> ~/.zshrc
exec zsh
```

Your regular font works. If you use Oh My Zsh or another prompt then make sure Boop is the last line in your `~/.zshrc`.

## What the marks mean

| Mark | What it means |
| --- | --- |
| `!` | You changed a file |
| `+` | A file is ready to commit |
| `?` | A file is new and git isn't watching it yet |
| `=` | Two people changed the same lines |
| `⇡` | You have commits to push |
| `⇣` | There are commits to pull |

If one shows up and you're not sure what to do next, [git hug](https://github.com/githugsdev/git-hug) tells you.

## Make it yours

Put any of these in your `~/.zshrc` above the line that loads Boop:

```
BOOP_HEART="★"
BOOP_FOLDERS=1
BOOP_FOLDER_COLOR=blue
BOOP_BRANCH_COLOR=magenta
BOOP_MARKS_COLOR=yellow
BOOP_GOOD_COLOR=green
BOOP_BAD_COLOR=red
```

The colors come from your terminal's theme. Mine is [GitHugs theme](https://githugs.dev/theme).

## Take it off

Delete the line that loads Boop from your `~/.zshrc` and open a new terminal.

## Support my projects

If you like it you can [support me on Ko-fi](https://ko-fi.com/githugs).

## License

[MIT](LICENSE). Use it, change it, and share it.
