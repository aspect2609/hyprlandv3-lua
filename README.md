# hyprlandv3-lua

Hyprland rice with native Lua config (Hyprland 0.57+). Flat and edge to edge:
no gaps, no rounding, and every colour comes from the current wallpaper.

<!-- Screenshot: add one as assets/screenshot.png and uncomment the line below.
![screenshot](assets/screenshot.png)
-->

## Install

On Arch, with [yay](https://github.com/Jguer/yay):

```sh
git clone https://github.com/aspect2609/hyprlandv3-lua.git
cd hyprlandv3-lua
./install.sh             # packages, dotfiles, GTK theme/icons/cursor
sudo system/install.sh   # optional: TLP power profile, charge limit, touchpad mode
```

- `packages.txt` lists every package the configs use; `install.sh` installs
  it through yay, so AUR packages are included.
- `stow.sh` symlinks `dots/` into `$HOME`. Stow refuses to overwrite real
  files, so move any existing configs it names out of the way first.
- `system/etc/` holds the files that live outside `$HOME` (`/etc/tlp.d`,
  `/etc/modprobe.d`); `system/install.sh` copies them into place.
- Firefox theming needs the Pywalfox add-on from addons.mozilla.org.

Wallpapers go in `~/Pictures/Wallpapers`. The current one is remembered in
`~/.local/state/waypaper/state.ini`, outside the repo.

## Layout

Hyprland config lives in `dots/.config/hypr/`:

- `hyprland.lua`: entry point that loads each file in `modules/`
- `modules/`: monitors, env, autostart, look, power, theme, input, keybinds,
  rules, dropterm, escclose, programs
- `scripts/battery-mode.sh`: battery saver (no blur/shadows/animations, VRR on,
  brightness capped at 40% and restored on plug-in, low battery warnings at 20%/10%)
- `scripts/popup-bar.py`: auto-hiding top bar (shown on empty workspaces or
  when the cursor touches the top edge)
- `scripts/keybinds.sh`: `SUPER + /` searchable cheat sheet of every bind
- `scripts/wallpaper.sh`: sets a wallpaper with an awww transition and re-themes
- `scripts/wallpaper-picker.sh`: `SUPER + W` thumbnail grid of `~/Pictures/Wallpapers`
- `scripts/dropterm.sh`: ``SUPER + ` `` drop-down terminal (Esc or clicking another window hides it)
- `scripts/media-inhibit.sh`: no dim/lock/screen-off while media is playing
- `hypridle.conf`, `hyprlock.conf`: these tools still use hyprlang `.conf`

## Features

- **Wallpaper theming**: `waybar/theme.sh` runs pywal on each wallpaper change
  and recolours window borders, waybar, rofi, kitty, swaync, GTK 3/4 apps,
  hyprlock, wlogout, btop, cava, fastfetch and Firefox (Pywalfox)
- **Smart borders**: a window alone on its workspace has no border
- **Spotlight launcher**: `SUPER + Space`
- **Wallpapers**: `SUPER + W` to pick, `SUPER + SHIFT + S` for a random one
- **OSD**: swayosd popups for volume/brightness keys
- **Clipboard history**: `SUPER + SHIFT + V` (cliphist)
- **Lock and power**: `SUPER + L` locks, `SUPER + Escape` opens the power menu (wlogout)
