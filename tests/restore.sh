#!/usr/bin/env bash
# Run as a normal user with the desktop dependencies installed.
set -euo pipefail
cd "$(dirname "$0")/.."
for script in install.sh scripts/*.sh config/*/scripts/*.sh; do bash -n "$script"; done
jq -e '.[0]["modules-left"]' config/waybar/config >/dev/null
diff -u packages.txt <(cut -d' ' -f1 versions.txt)

sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
real_home=$HOME
export HOME="$sandbox/home" XDG_RUNTIME_DIR="$sandbox/run"
export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
unset HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY DISPLAY DBUS_SESSION_BUS_ADDRESS
mkdir -m 700 "$HOME" "$XDG_RUNTIME_DIR" "$sandbox/bin"
export PATH="$sandbox/bin:$PATH"
# No system operations or writes to the desktop's settings database.
cat > "$sandbox/bin/sudo" <<'MOCK'
#!/bin/bash
echo "$*" >> "$HOME/commands"
MOCK
cat > "$sandbox/bin/pacman" <<'MOCK'
#!/bin/bash
exit 1
MOCK
cat > "$sandbox/bin/gsettings" <<'MOCK'
#!/bin/bash
echo "$*" >> "$HOME/commands"
if [[ $1 == get ]]; then echo "'default'"; fi
MOCK
chmod +x "$sandbox"/bin/*
bash install.sh --dry-run >/dev/null
[[ -z $(ls -A "$HOME") ]]
if [[ ! -e /usr/share/Kvantum/KvGnomeDark ]]; then
    mkdir -p "$HOME/.local/opt/gruvbox/usr/share"
    ln -s "$real_home/.local/opt/gruvbox/usr/share/Kvantum" "$HOME/.local/opt/gruvbox/usr/share/"
fi
if [[ ! -e /usr/share/icons/Papirus-Dark ]]; then
    mkdir -p "$HOME/.local/share/icons"
    ln -s "$real_home/.local/share/icons/Papirus-Dark" "$HOME/.local/share/icons/"
fi
echo '# local shell' > "$HOME/.bashrc"
mkdir -p "$HOME/.config/kitty"
echo old > "$HOME/.config/kitty/kitty.conf"
echo untouched > "$HOME/.config/kitty/unrelated"
mkdir -p "$HOME/.config/fastfetch"
echo '{}' > "$HOME/.config/fastfetch/config.jsonc"
bash install.sh
grep -qx '{}' "$HOME/.config/fastfetch/config.jsonc"
if grep -q fastfetch "$HOME/.bashrc"; then exit 1; fi
[[ $(kreadconfig6 --file dolphinrc --group UiSettings --key ColorScheme) == Gruvbox ]]
[[ $(kreadconfig6 --file kdeglobals --group General --key TerminalApplication) == kitty ]]
[[ $(kreadconfig6 --file kdeglobals --group General --key TerminalService) == kitty.desktop ]]
[[ -f $HOME/.local/share/color-schemes/Gruvbox.colors ]]
[[ -x $HOME/.local/bin/wlogout && -s $HOME/.config/Kvantum/Gruvbox/Gruvbox.svg ]]
[[ -f $HOME/.local/share/icons/Gruvbox-Papirus/48x48/places/folder.svg ]]
grep -q '^pacman -Syu --needed hyprland ' "$HOME/commands"
grep -qx 'systemctl enable NetworkManager bluetooth power-profiles-daemon' "$HOME/commands"
grep -qx 'set org.gnome.desktop.interface color-scheme prefer-dark' "$HOME/commands"
grep -qx old "$XDG_STATE_HOME"/hyprland-backups/*/.config/kitty/kitty.conf
grep -qx '# local shell' "$XDG_STATE_HOME"/hyprland-backups/*/.bashrc
grep -qx untouched "$HOME/.config/kitty/unrelated"
[[ -d $HOME/Screenshots && -x $HOME/.config/hypr/scripts/cliphist-wofi-img.sh ]]
verify() {
    Hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua" 2>&1 | grep 'config ok'
}
verify
bash install.sh --config-only > "$sandbox/repeat"
! grep -q '^Install ' "$sandbox/repeat" || exit 1
[[ $(grep -c 'starship init bash' "$HOME/.bashrc") == 1 ]]
bash install.sh --config-only --portable
grep -q preferred "$HOME/.config/hypr/monitors.lua"
verify
echo 'Restore checks passed.'
