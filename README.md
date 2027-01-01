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
  not `.zsh`. Installers run in alphabetical order unless a `# requires: topic`
  header declares other topics as prerequisites, which then run first. An
  installer run alone checks its prerequisites with `require_cmd` and names the
  installer to run first. They are logged to `install.log` and skipped if they
  succeeded within the last 24 hours (`script/install --force` runs them all).
  `script/install --list` prints the planned order without running installers.
  Platform checks live in `script/env.sh`, which every installer sources so it
  also works when run alone. It loads `~/.localrc` and exports `IS_WSL` and
  `IS_SEL`. Work-network steps run only when `~/.localrc` exports
  `SEL_AD_DOMAIN` and the related `SEL_*` values.
- **topic/.nowsl**: A topic containing a `.nowsl` file is skipped on WSL: its
  `install.sh` isn't run and its `*.symlink`/`*.config_symlink` files aren't
  linked. Use it for desktop or hardware topics that belong on the Windows side.
- **topic/\*.symlink**: Any file ending in `*.symlink` gets symlinked into your
  `$HOME`. This is so you can keep all of those versioned in your dotfiles but
  still keep those autoloaded files in your home directory. These get symlinked
  in when you run `script/bootstrap`.

## tmux development windows

New tmux sessions open a `dotfiles` window in `$PROJECTS/dotfiles`. Override the
project list in `~/.localrc` with alternating window labels and directories
relative to `$PROJECTS`:

```zsh
export PROJECTS="$HOME/Code"
TMUX_DEV_PROJECTS=(
  api backend
  web frontend
)
```

Project directories must already exist. Set `TMUX_DEV_PROJECTS=()` to disable
project windows.

Each window starts in its project directory with equal left and right columns.
The right column has three panes, sized 2:1:1 from top to bottom. The left pane
starts `nvim`; the right panes start with idle shells. Commands are typed into
normal shells with tmux `send-keys`, so exiting a command returns to the shell.

Override the layout weights and startup commands in `~/.localrc`:

```zsh
TMUX_DEV_COLUMNS=(1 1)          # left and right width weights
TMUX_DEV_RROWS=(2 1 1)          # right pane height weights; one or more entries
TMUX_DEV_COMMANDS=(
  nvim                        # left
  ''                          # top right
  'git status'                # middle right
  ''                          # bottom right
)
```

Weights must be positive integers. Commands follow pane order: left, then right
from top to bottom. Empty commands leave a shell idle; set the first command to
`''` to disable `nvim`. Missing command entries leave those panes idle.

Reattaching or reloading tmux does not recreate the windows. Run `tmux-dev`
inside a session to add configured projects manually; existing generated project
windows are skipped. Existing windows are left in place.

## time tracking

`today` reconstructs a workday from local signals. It estimates time; it never
posts worklogs. The report has four parts:

- **Timeline:** only time not tied to an issue key. Idle gaps, unknown activity,
  and repositories or PRs without a key appear; attributed time does not.
  Same-kind idle or email stretches inside a block merge into one line with
  their times. Browser blurbs under a minute inside a dev block show as
  `interruption`.
- **Totals:** worked time split into active and idle, then per kind (dev,
  meeting, review, email, idle, unknown) and per issue key, each rounded up to
  the next 5 minutes after aggregation. Idle gaps count toward worked time but
  not toward any issue. Totals over 60 minutes print as decimal hours.
- **Lunch (`--lunch`):** off by default. The longest idle gap of 20 minutes or
  more that overlaps 11:00-14:00 becomes a `lunch` row, counted in no total.
  `--lunch 70m` takes 70 minutes from that gap's start, capped at the gap, so
  active time is never lunch; the rest stays idle.
- **Unattributed (?):** the `?` total split by source, largest first, with spans
  of 5 minutes or more.
- **Total hours:** the working window, rounded up once.

`--json` keeps the full timeline, every span, and totals in minutes.

Working hours:

- Each day is one window from first to last activity, extended to now for a live
  report. Gaps inside it count as `idle`, so lunch shows as idle rather than
  splitting the day.
- A cluster of activity more than three hours from any other, with under 5
  minutes of activity in total, is a stray and is dropped.

Issue attribution, first match wins:

1. The branch name. For a browser tab or a plugin block with a `url` or `title`:
   a URL path segment that is exactly an issue key (such as Jira
   `/browse/RDTL-915`), then a bracketed key in the page title (such as
   `[RDTL-915] Summary - Jira`). Query strings and bare title matches are
   ignored.
2. The branch's pull request title, then its body. Your own PR pages in the
   browser use the PR's title and body.
3. A plugin branch mapping, then the Copilot prompt active on the branch.
4. The branch it was created from, up to three levels, never `main`, `master`,
   `develop`, or `trunk`. Stacked branches without a PR count toward the parent
   PR's issue. A deleted branch uses the source of its earliest checkout in the
   `HEAD` reflog.
5. Plugin label, repository, and kind mappings.
6. Up to 5 minutes of browsing with no issue, such as a search, sign-in, or new
   tab, takes the issue of the dev or review work next to it when that work
   agrees on one issue.

Reviewed pull requests use the PR title, then its body, then its conversation
comments, where bots such as Dependabot get their Jira link.

Classification:

- Review events for one pull request group across gaps up to four
  `AW_IDLE_SECONDS` intervals (12 minutes by default). Review wins over
  overlapping dev activity.
- Other repository pages on a review host, including your own PRs, count as
  `dev` on that repository.
- Browser hosts matching `TODAY_BROWSER_REPO_MAP`, such as a deployed app under
  test, count as `dev` on the mapped repository.
- Outlook on the web mail tabs count as `email`.

```sh
today                     # today so far
today 2026-12-15          # a past day
today --from MON --to FRI # a range, one section per day
today --json              # same data as JSON
today --lunch             # exclude the longest midday idle gap as lunch
today --lunch 70m fri     # exclude 70m from the start of that gap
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
`<plugin> <start-iso> <end-iso>` and prints JSONL, one object per line.

- **Block lines** add activity:
  `{"start", "end", "kind", "label", "issue", "url", "title"}` (`issue`, `url`,
  and `title` optional; `url` and `title` feed issue attribution).
- **Mapping lines** assign an issue key when nothing else found one. The key can
  be any label, such as `Admin: Other`.
  - `{"branch", "issue"}`
  - `{"label", "issue"}`: regex searched in the block label, such as a meeting
    title.
  - `{"repo", "issue"}`: repository directory name.
  - `{"kind", "issue"}`: for example `email`.

Configuration, typically in `~/.localrc`:

| Variable                 | Default                                                   | Purpose                                                                                   |
| ------------------------ | --------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| `AW_HOST`, `AW_PORT`     | `127.0.0.1`, `5600`                                       | ActivityWatch server; rerun the installer after changing                                  |
| `AW_IDLE_SECONDS`        | `180`                                                     | input older than this counts as idle                                                      |
| `AW_POLL_SECONDS`        | `15`                                                      | tmux watcher poll interval                                                                |
| `PROJECTS`               | `~/Code`                                                  | where git repos are found                                                                 |
| `GH_HOST`                | unset (inferred from Git remotes; otherwise `github.com`) | override the GitHub host for `gh api`; hosts without a `gh auth status` login are skipped |
| `TODAY_REVIEW_HOSTS`     | discovered Git remote hosts, or `$GH_HOST`                | logged-in hosts whose `/pull/` URLs count as review                                       |
| `TODAY_ISSUE_PATTERN`    | `[A-Z][A-Z0-9]+-[0-9]+`                                   | issue key regex                                                                           |
| `TODAY_BROWSER_REPO_MAP` | unset                                                     | `host-glob=repo` pairs, space- or comma-separated; matching browser tabs count as dev     |
| `TODAY_PROMPT_MINUTES`   | `5`                                                       | how long a Copilot prompt keeps its branch active                                         |
| `TODAY_SOURCES_DIR`      | `~/.config/today/sources.d`                               | source plugins                                                                            |
| `TODAY_PLUGIN_TIMEOUT`   | `20`                                                      | seconds before a plugin is abandoned                                                      |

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
