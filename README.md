# xozoid does dotfiles

Your dotfiles are how you personalize your system. These are mine.

The project is topic-centric — everything is split into directories for the main
areas I use (git, zsh, system libraries, and so on).

## topical

Everything's built around topic areas. If you're adding a new area to your
forked dotfiles — say, "Java" — you can simply add a `java` directory and put
files in there. Anything with an extension of `.zsh` will get automatically
included into your shell. Anything with an extension of `.symlink` will get
symlinked without extension into `$HOME` when you run `script/bootstrap`.

## what's inside

A lot of stuff. Seriously, a lot of stuff. Check them out in the file browser
above and see what components may mesh up with you.
[Fork it](https://github.com/WattsUp/dotfiles/fork), remove what you don't use,
and build on what you do use.

## components

There's a few special files in the hierarchy.

- **bin/**: Anything in `bin/` will get added to your `$PATH` and be made
  available everywhere.
- **topic/\*.zsh**: Any files ending in `.zsh` get loaded into your environment.
- **topic/path.zsh**: Any file named `path.zsh` is loaded first and is expected
  to setup `$PATH` or similar.
- **topic/completion.zsh**: Any file named `completion.zsh` is loaded last and
  is expected to setup autocomplete.
- **topic/install.sh**: Any file named `install.sh` is executed when you run
  `script/install`. To avoid being loaded automatically, its extension is `.sh`,
  not `.zsh`. Installers run in sorted order, are logged to `install.log`, and
  are skipped if they succeeded within the last 24 hours (`script/install
  --force` runs them all). Platform checks live in `script/env.sh`, which every
  installer sources so it also works when run alone. It loads `~/.localrc` and
  exports `IS_WSL` and `IS_SEL`. Work-network steps run only when
  `~/.localrc` exports `SEL_AD_DOMAIN` and the related `SEL_*`
  values.
- **topic/.nowsl**: A topic containing a `.nowsl` file is skipped on WSL: its
  `install.sh` isn't run and its `*.symlink`/`*.config_symlink` files aren't
  linked. Use it for desktop or hardware topics that belong on the Windows side.
- **topic/\*.symlink**: Any file ending in `*.symlink` gets symlinked into your
  `$HOME`. This is so you can keep all of those versioned in your dotfiles but
  still keep those autoloaded files in your home directory. These get symlinked
  in when you run `script/bootstrap`.

## time tracking

`today` reconstructs a workday from local signals and prints a timeline plus
totals per kind (dev, meeting, review, unknown) and per issue key. It estimates
time; it never posts worklogs.

```sh
today                     # today so far
today 2026-12-15          # a past day
today --from MON --to FRI # a range, one section per day
today --json              # same data as JSON
```

The `activitywatch` topic installs the pieces it reads from:

- `aw-server`, a systemd user unit bound to `127.0.0.1:5600`. Data stays on the
  machine.
- `aw-watcher-tmux`, a systemd user unit that sends a heartbeat for the active
  tmux pane every 15 seconds while there was input in the last
  `AW_IDLE_SECONDS`. It records when input happened, never what was typed. tmux
  hooks also send a heartbeat on pane, window, and session switches.
- The browser's ActivityWatch Web Watcher extension. When the browser runs on
  another machine, forward the port in `~/.ssh/config`:

  ```
  LocalForward 5600 127.0.0.1:5600
  ```

`today` also reads zsh history, git reflogs under `$PROJECTS`, Copilot CLI
session events, and your PR activity through `gh api`. A source that fails
prints a warning and the report continues.

Source plugins: every executable in `TODAY_SOURCES_DIR` runs as
`<plugin> <start-iso> <end-iso>` and prints JSONL, one object per line. Block
lines are `{"start", "end", "kind", "label", "issue"}` (`issue` optional);
mapping lines are `{"branch", "issue"}`.

Configuration, typically in `~/.localrc`:

| Variable | Default | Purpose |
|---|---|---|
| `AW_HOST`, `AW_PORT` | `127.0.0.1`, `5600` | ActivityWatch server; rerun the installer after changing |
| `AW_IDLE_SECONDS` | `180` | input older than this counts as idle |
| `AW_POLL_SECONDS` | `15` | tmux watcher poll interval |
| `PROJECTS` | `~/Code` | where git repos are found |
| `GH_HOST` | `github.com` | GitHub host for `gh api` |
| `TODAY_REVIEW_HOSTS` | `$GH_HOST` | hosts whose `/pull/` URLs count as review |
| `TODAY_ISSUE_PATTERN` | `[A-Z][A-Z0-9]+-[0-9]+` | issue key regex |
| `TODAY_PROMPT_MINUTES` | `5` | how long a Copilot prompt keeps its branch active |
| `TODAY_SOURCES_DIR` | `~/.config/today/sources.d` | source plugins |
| `TODAY_PLUGIN_TIMEOUT` | `20` | seconds before a plugin is abandoned |

## install

Run this:

```sh
git clone https://github.com/xozoid/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
script/bootstrap
```

This will symlink the appropriate files in `.dotfiles` to your home directory.
Everything is configured and tweaked within `~/.dotfiles`.

The main file you'll want to change right off the bat is `zsh/zshrc.symlink`,
which sets up a few paths that'll be different on your particular machine.

## bugs

I use this as _my_ dotfiles, so there's a good chance I may break something if I
forget to make a check for a dependency.

If you run into any blockers, please
[open an issue](https://github.com/WattsUp/dotfiles/issues) on this repository!

## thanks

Forked from [Zach Holman](http://github.com/holman)'s excellent
[dotfiles](https://github.com/holman/dotfiles), whose topic-centric approach and
philosophy on
[why dotfiles should be forked](http://zachholman.com/2010/08/dotfiles-are-meant-to-be-forked/)
inspired this project.
