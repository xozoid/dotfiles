---
name: bash-conventions
description: >-
  Bash command conventions for this environment - load at session start before
  any shell commands. Critical rules: no ../parent paths anywhere, activate venv
  from repo root before cd-ing into subdirectories.
---

## Directory navigation

- **Never use `cd ..` or `../` parent references** in bash commands - parent
  directory traversal breaks the allowed-tools/commands restrictions in this
  environment.
- Always navigate from the repo root or use absolute paths instead. Example:
  instead of `cd ../../sw/app.metrics`, do
  `cd /home/braddavi/Code/half_u_clock/sw/app.metrics`.

## Avoiding approval prompts

- Write and change files only with the `create` and `edit` tools. Never use
  `sed -i`, `cat > file <<EOF`, `tee`, or `echo > file` to modify files.
- For anything beyond a simple command (inline Python, PowerShell, loops,
  multi-step logic), `create` a script in `.scratch/` and run it instead of
  inlining it in the shell command.
- Avoid `for`/`while`/`case` loops and `$(...)`/backtick command substitution in
  shell commands; use `grep -rl`, `git grep`, pipes, or a `.scratch/` script.
- Put temporary files in the repo's `.scratch/`, never `/tmp` or `/var/tmp`.
  Redirecting output into `/tmp` is hard-denied.
- Run Python as `python .scratch/<name>.py`, `python tools/<name>.py`, or
  `python -m pytest|ruff|basedpyright|coverage`. Don't use `python -c` or
  `python - <<EOF`; they need manual approval.
- Never use `find ... | xargs` or `xargs sh -c`; write a `.scratch/` script.
- Run unrelated commands as separate tool calls instead of chaining them with
  `;` or `&&`. One unapproved segment, such as an unlisted program or a path
  outside the repo, makes the whole chain prompt.
- Don't wrap commands in `env`, `timeout`, `time`, or `nohup`; wrapped commands
  always prompt. Plain `VAR=value cmd` prefixes are fine.

## Python venv

- **Activate the venv BEFORE `cd`-ing into a subdirectory**, not after. The venv
  lives at the repo root (`.venv`), so activate it first:
  ```
  cd /home/braddavi/Code/half_u_clock && source .venv/bin/activate && cd sw/...
  ```
  Activating after a `cd` into a subfolder requires `../` navigation to reach
  the venv, which is not allowed.
