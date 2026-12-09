#!/usr/bin/env bash
# Auto-hide top bar: always shown on empty workspaces; otherwise hidden until
# the cursor touches the top edge, and hidden again once it leaves the bar area. The bar overlays
# windows (exclusive: false in config.jsonc), so windows keep the full height.

SHOW_ZONE=2     # px from the top edge that reveals the bar
HIDE_ZONE=60    # px; bar stays up while the cursor is above this

pid=""
visible=0

while true; do
    # Re-find waybar each tick so this survives reload.sh restarts.
    cur=$(pgrep -nf "waybar -c .*/config.jsonc")
    if [ "$cur" != "$pid" ]; then
        pid=$cur
        visible=0   # a fresh waybar starts hidden
    fi

    if [ -n "$pid" ]; then
        y=$(hyprctl cursorpos 2>/dev/null | cut -d, -f2 | tr -d ' ')
        windows=$(hyprctl activeworkspace 2>/dev/null | awk '/windows:/ {print $2}')
        if [ "$windows" = "0" ]; then
            [ "$visible" -eq 0 ] && kill -USR1 "$pid" && visible=1
        elif [ -n "$y" ]; then
            if [ "$visible" -eq 0 ] && [ "$y" -le "$SHOW_ZONE" ]; then
                kill -USR1 "$pid" && visible=1
            elif [ "$visible" -eq 1 ] && [ "$y" -gt "$HIDE_ZONE" ]; then
                kill -USR1 "$pid" && visible=0
            fi
        fi
    fi

    sleep 0.1
done
