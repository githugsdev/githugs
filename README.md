# githugs

Little things for your terminal:

- A zsh prompt with a heart that turns red when something breaks
- `git hug` for when git yells at you
- `git bye` for when you're done for the night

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

If you don't want the prompt then skip the last two lines. `git hug` and `git bye` work in any shell.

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

Change it with the `githugs` command. You'll see it right away and it remembers for next time:

```
githugs heart ★
githugs folders 1
githugs colors neon
githugs folder bubblegum
```

| Command | What it changes |
| --- | --- |
| `githugs` | Nothing. It shows what you have now |
| `githugs heart` | The heart. Any character or emoji works |
| `githugs folders` | How many folders to show. `0` is all of them |
| `githugs colors` | `neon` for my colors or `terminal` for your terminal's theme |
| `githugs folder`, `branch`, `marks`, `good`, or `bad` | The color of that part |
| `githugs help` | Nothing. It lists the commands and the color names |
| `githugs reset` | Puts everything back |

The neon colors look best on a dark background. They're from [GitHugs theme](https://githugs.dev/theme).

Your picks are saved in `~/.config/githugs/settings.zsh`. You can also put settings in your `~/.zshrc` like `GITHUGS_HEART="★"` or `GITHUGS_FOLDER_COLOR=blue`. The command wins if you do both.

## git hug

Type this when you're not sure what to do next. It looks at your project and picks one thing:

```
git hug
```

Put `hug` in front of any git command and it'll help if it breaks:

```
git hug push
```

It asks before it runs anything. Pressing enter means no. If the fix breaks too then it explains that one.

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

## git bye

Type this before you close your laptop. It checks every project you have and tells you what you forgot to commit or push:

```
git bye
```

```
♡ Before you go

  links                    2 to commit  1 to push
  search                   1 to push

  Only on this computer: hq
```

It only looks. It never commits or pushes for you.

It checks `~/Developer`. If your projects are in a different folder then tell it where:

```
git config --global bye.folder ~/Code
```

Folders that start with a dot or an underscore get skipped.

This closes your terminal if everything is pushed and stays open if it isn't:

```
git bye && exit
```

## Take it off

Delete the githugs line from your `~/.zshrc` and run `brew uninstall githugs`.

## Support my projects

If you like it you can [support me on Ko-fi](https://ko-fi.com/githugs).

## License

[MIT](LICENSE). Use it, change it, and share it.
