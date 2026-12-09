#!/usr/bin/env bash
# Set the wallpaper with an awww transition, remember it, and re-theme.
#   wallpaper.sh <image>    set a new wallpaper (then runs waybar/theme.sh)
#   wallpaper.sh --restore  show the remembered one (at login; autostart
#                           runs theme.sh itself before waybar)
# The current wallpaper is kept in waypaper's state file (use_xdg_state in
# config.ini), outside the repo; theme.sh and the picker read it too.

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/waypaper/state.ini"

current() { grep '^wallpaper' "$STATE" 2>/dev/null | cut -d'=' -f2 | xargs | sed "s|~|$HOME|"; }

if [ "$1" = --restore ]; then
    img=$(current)
else
    img=$(realpath "$1")
fi
[ -f "$img" ] || { echo "No such image: $img" >&2; exit 1; }

if ! awww query >/dev/null 2>&1; then
    # --no-cache: otherwise the daemon restores its own last image over ours
    awww-daemon --no-cache >/dev/null 2>&1 &
    for _ in $(seq 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done
fi

awww img "$img" --transition-type any --transition-fps 60 --transition-duration 1

[ "$1" = --restore ] && exit
if grep -q '^wallpaper' "$STATE" 2>/dev/null; then
    sed -i "s|^wallpaper = .*|wallpaper = ${img/#$HOME/\~}|" "$STATE"
else
    mkdir -p "$(dirname "$STATE")"
    printf '[State]\nfolder = ~/Pictures/Wallpapers\nmonitors = All\nwallpaper = %s\n' "${img/#$HOME/\~}" > "$STATE"
fi
~/.config/waybar/theme.sh
