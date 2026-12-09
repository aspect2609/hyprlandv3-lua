#!/usr/bin/env bash
# Set up the rice on an Arch install: packages, dotfiles, GTK settings.
#   ./install.sh            everything below
# Then, optionally:  sudo system/install.sh   (TLP profile, touchpad mode)
set -euo pipefail

repo="$(dirname "$(realpath "$0")")"

command -v yay >/dev/null || { echo "yay is needed for the AUR packages: https://github.com/Jguer/yay" >&2; exit 1; }

echo ":: Installing packages"
sed 's/#.*//; s/[[:space:]]*$//; /^$/d' "$repo/packages.txt" | yay -S --needed -

echo ":: Linking dotfiles"
"$repo/stow.sh"

echo ":: GTK theme, icons and cursor"
gsettings set org.gnome.desktop.interface gtk-theme   adw-gtk3-dark
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
gsettings set org.gnome.desktop.interface icon-theme  Tela-circle-black-dark
gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Classic
gsettings set org.gnome.desktop.interface cursor-size 24

echo ":: Pywalfox native host"
pywalfox install

mkdir -p ~/Pictures/Wallpapers

cat <<'MSG'

Done. Next:
  - Put wallpapers in ~/Pictures/Wallpapers, then pick one with SUPER + W
  - Install the Pywalfox add-on in Firefox
  - Optional: sudo system/install.sh   (TLP power profile, charge limit, touchpad)
  - Log out and start Hyprland
MSG
