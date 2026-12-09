# Bradley Davis does dotfiles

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

## install

Run this:

```sh
git clone https://github.com/WattsUp/dotfiles.git ~/.dotfiles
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
