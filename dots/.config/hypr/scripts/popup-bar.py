#!/usr/bin/env python3
"""Auto-hide top bar: always shown on empty workspaces; otherwise hidden until
the cursor touches the top edge, and hidden again once it leaves the bar area.
The bar overlays windows (exclusive: false in config.jsonc), so windows keep
the full height.

Talks to Hyprland's socket directly instead of running hyprctl: a query costs
well under a millisecond rather than ~10 ms of CPU, so the cursor can be
polled often enough that the bar appears without lag.

Waybar only offers "toggle", and a reload (theme.sh sends SIGUSR2 on every
wallpaper change) changes its visibility behind our back. So the bar's real
state is read from Hyprland's layer list (waybar "hides" by moving its
surface from the top layer, 2, to the bottom one) before every toggle and
about once a second, instead of trusting what we last asked for.
"""

import json
import os
import re
import signal
import socket
import time

SHOW_ZONE = 2     # px from the top edge that reveals the bar
HIDE_ZONE = 60    # px; bar stays up while the cursor is above this
TICK = 0.016      # s between cursor checks (~60 Hz)
RESYNC = 1.0      # s between layer-list checks

SOCK = os.path.join(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"),
                    "hypr", os.environ["HYPRLAND_INSTANCE_SIGNATURE"], ".socket.sock")
CMDLINE = re.compile(rb"^waybar\0-c\0.*/config\.jsonc\0")


def hypr(cmd):
    """Send one request (e.g. "j/cursorpos") and return the parsed JSON."""
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
        s.connect(SOCK)
        s.sendall(cmd.encode())
        buf = b""
        while chunk := s.recv(65536):
            buf += chunk
    return json.loads(buf)


def find_waybar():
    """Newest process whose command line is `waybar -c .../config.jsonc`."""
    best = None
    for d in os.listdir("/proc"):
        if not d.isdigit():
            continue
        try:
            with open(f"/proc/{d}/cmdline", "rb") as f:
                if CMDLINE.match(f.read()):
                    best = max(best or 0, int(d))
        except OSError:
            pass
    return best


def alive(pid):
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


def is_visible(pid):
    for mon in hypr("j/layers").values():
        for level in ("2", "3"):
            if any(l["pid"] == pid for l in mon["levels"].get(level, [])):
                return True
    return False


def main():
    pid = None
    visible = False
    last_sync = 0.0

    def set_visible(want):
        nonlocal visible
        visible = is_visible(pid)
        if visible != want:
            os.kill(pid, signal.SIGUSR1)
            visible = want

    while True:
        time.sleep(TICK)
        try:
            # Re-find waybar when it goes away (reload.sh restarts it).
            if pid is None or not alive(pid):
                pid = find_waybar()
                last_sync = 0.0
                if pid is None:
                    time.sleep(0.5)
                    continue

            now = time.monotonic()
            if now - last_sync >= RESYNC:
                visible = is_visible(pid)
                last_sync = now

            if hypr("j/activeworkspace").get("windows") == 0:
                if not visible:
                    set_visible(True)
                continue

            y = hypr("j/cursorpos")["y"]
            if not visible and y <= SHOW_ZONE:
                set_visible(True)
            elif visible and y > HIDE_ZONE:
                set_visible(False)
        except (OSError, ValueError, KeyError):
            # Hyprland busy/reloading or waybar mid-restart: try again.
            pid = None if pid and not alive(pid) else pid
            time.sleep(0.2)


if __name__ == "__main__":
    main()
