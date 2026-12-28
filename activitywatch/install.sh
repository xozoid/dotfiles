#!/bin/sh
#
# ActivityWatch server for local time tracking (aw-watcher-web and friends).
#
# requires: python tmux
#
# Runs as a systemd user unit bound to localhost only. From another machine,
# reach it over SSH with: LocalForward 5600 127.0.0.1:5600
# AW_HOST and AW_PORT (e.g. in ~/.localrc) override the bind address; rerun
# this installer after changing them.
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd uv python
require_cmd tmux tmux

# aw-core reads bucket dates with iso8601.parse_date, which peewee 4 breaks
# by returning datetime objects instead of strings.
uv tool install --upgrade aw-server --with "peewee<4"

UNIT_DIR="$HOME/.config/systemd/user"
ENV_FILE="$HOME/.config/activitywatch/aw-server.env"
mkdir -p "$UNIT_DIR" "$(dirname "$ENV_FILE")"
AW_DIR="$(cd "$(dirname "$0")" && pwd)"
ln -sf "$AW_DIR/aw-server.service" "$UNIT_DIR/aw-server.service"
ln -sf "$AW_DIR/aw-watcher-tmux.service" "$UNIT_DIR/aw-watcher-tmux.service"
printf 'AW_HOST=%s\nAW_PORT=%s\n' "${AW_HOST:-127.0.0.1}" "${AW_PORT:-5600}" > "$ENV_FILE"

systemctl --user daemon-reload
systemctl --user enable aw-server.service
systemctl --user restart aw-server.service
systemctl --user enable aw-watcher-tmux.service
systemctl --user restart aw-watcher-tmux.service
