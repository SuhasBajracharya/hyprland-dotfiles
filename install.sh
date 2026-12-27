#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
full=true portable=false preview=false
for arg in "$@"; do
    case $arg in
        --config-only) full=false ;;
        --portable) portable=true ;;
        --dry-run) preview=true ;;
        -h|--help) echo 'Usage: bash install.sh [--config-only] [--portable] [--dry-run]'; exit 0 ;;
        *) echo "Unknown option $arg. Try --help." >&2; exit 2 ;;
    esac
done
die() { echo "$*" >&2; exit 1; }
(( EUID != 0 )) || die 'Run as your desktop user. The script calls sudo for pacman.'
[[ ${HOME:-} == /* && $HOME != / ]] || die 'Expected an absolute home directory.'
[[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" ]] || die 'This setup uses ~/.config.'

mapfile -t packages < packages.txt
if $full; then
    echo "Full Arch upgrade and package installation: ${packages[*]}"
    echo 'Build wlogout and install Bibata, Gruvbox GTK, Qt and Papirus themes. Enable newly installed desktop services for the next boot.'
    if ! $preview; then
        command -v pacman >/dev/null && command -v sudo >/dev/null || die 'Requires Arch Linux and sudo.'
        services=()
        for pair in networkmanager:NetworkManager bluez:bluetooth power-profiles-daemon:power-profiles-daemon; do
            if ! pacman -Q "${pair%:*}" >/dev/null 2>&1; then
                services+=("${pair#*:}")
            fi
        done
        sudo pacman -Syu --needed "${packages[@]}"
    fi
fi

stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
mkdir "$stage/.config"
cp -R config/. "$stage/.config/"
mkdir -p "$stage/.local/share"
cp -R share/. "$stage/.local/share/"
if ! $preview; then
    python scripts/theme.py "$stage"
    if $full; then bash scripts/extras.sh "$stage"; fi
fi
if $portable; then
    echo 'Using preferred display modes and unpinned workspaces.'
    echo 'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })' > "$stage/.config/hypr/monitors.lua"
    echo '-- No output assignments on this machine.' > "$stage/.config/hypr/workspaces.lua"
fi
if [[ -f $HOME/.bashrc ]]; then
    cp -p "$HOME/.bashrc" "$stage/.bashrc"
else
    touch "$stage/.bashrc"
fi
if ! grep -Eq '^[^#]*starship[[:space:]]+init[[:space:]]+bash' "$stage/.bashrc"; then
    cat >> "$stage/.bashrc" <<'BASHRC'

# Hyprland dotfiles
if [[ $- == *i* ]] && command -v starship >/dev/null; then
    eval "$(starship init bash)"
fi
BASHRC
fi
if ! grep -q '^[[:space:]]*fastfetch' "$stage/.bashrc"; then
    cat >> "$stage/.bashrc" <<'BASHRC'

# Show a compact system summary once per interactive Kitty terminal.
if [[ $- == *i* && -n ${KITTY_WINDOW_ID:-} && -z ${GRUVBOX_FETCH_SHOWN:-} ]] && command -v fastfetch >/dev/null; then
    export GRUVBOX_FETCH_SHOWN=1
    fastfetch
fi
BASHRC
fi

# Install the entry point last so the Lua modules are already available.
main=.config/hypr/hyprland.lua
mapfile -d '' -t files < <(cd "$stage" && find . -type f ! -path "./$main" -printf '%P\0' | sort -z)
files+=("$main")
changes=()
for rel in "${files[@]}"; do
    dest="$HOME/$rel"
    parent=$(dirname "$dest")
    while [[ $parent != "$HOME" ]]; do
        [[ ! -L $parent ]] || die "Refusing to write through a symlink at $parent"
        [[ ! -e $parent || -d $parent ]] || die "Expected a directory at $parent"
        parent=$(dirname "$parent")
    done
    [[ ! -e $dest || -f $dest || -L $dest ]] || die "Expected a regular file at $dest"
    if [[ -f $dest && ! -L $dest ]] && cmp -s "$stage/$rel" "$dest"; then
        [[ $rel == *.sh && ! -x $dest ]] || continue
    fi
    changes+=("$rel")
    case $rel in
        .local/share/icons/*/*/*) ;;
        *) echo "Install $dest" ;;
    esac
done
echo "Ensure $HOME/Screenshots exists."
$preview && exit 0

backup=""
make_backup() {
    if [[ -z $backup ]]; then
        mkdir -p "$HOME/.local/state/hyprland-backups"
        backup=$(mktemp -d "$HOME/.local/state/hyprland-backups/$(date +%Y%m%d-%H%M%S)-XXXXXX")
        echo "Backup directory: $backup"
    fi
}
# Copy every affected original before replacing any of them.
for rel in "${changes[@]}"; do
    if [[ -e $HOME/$rel || -L $HOME/$rel ]]; then
        make_backup
        mkdir -p "$backup/$(dirname "$rel")"
        cp -a -- "$HOME/$rel" "$backup/$rel"
    fi
done
mkdir -p "$HOME/Screenshots"
for rel in "${changes[@]}"; do
    dest="$HOME/$rel"
    mkdir -p "$(dirname "$dest")"
    tmp=$(mktemp "$dest.XXXXXX")
    cp -p -- "$stage/$rel" "$tmp"
    if [[ $rel == *.sh || $rel == .local/bin/* ]]; then chmod u+x "$tmp"; fi
    mv -fT -- "$tmp" "$dest"
done

if $full; then
    if (( ${#services[@]} )); then
        sudo systemctl enable "${services[@]}"
    fi
    make_backup
    settings=(gsettings)
    if [[ -z ${DBUS_SESSION_BUS_ADDRESS:-} && ! -S ${XDG_RUNTIME_DIR:-/run/user/$UID}/bus ]]; then
        settings=(dbus-run-session -- gsettings)
    fi
    schema=org.gnome.desktop.interface
    for key in gtk-theme color-scheme icon-theme cursor-theme; do
        old=$("${settings[@]}" get "$schema" "$key")
        printf 'gsettings set %q %q %q\n' "$schema" "$key" "$old" >> "$backup/restore-gtk.sh"
    done
    "${settings[@]}" set "$schema" gtk-theme Gruvbox
    "${settings[@]}" set "$schema" icon-theme Gruvbox-Papirus
    "${settings[@]}" set "$schema" cursor-theme Bibata-Modern-Classic
    "${settings[@]}" set "$schema" color-scheme prefer-dark
fi
echo 'Installed. Log into a fresh Hyprland session or run start-hyprland from a TTY.'
