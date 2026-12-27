# Hyprland on Arch Linux

A 144 Hz laptop setup with a Gruvbox-style Waybar, translucent Kitty windows, Wofi and a golden Erdtree wallpaper. The main modifier is **Alt**.

![Bundled Erdtree wallpaper](config/hypr/wallpapers/erdtree.jpg)

## Restore

Start with Arch Linux, working graphics drivers, internet access, Git and a user with sudo access. Run these commands as that user, preferably from a TTY outside Hyprland.

```bash
git clone https://github.com/SuhasBajracharya/hyprland-dotfiles.git
cd hyprland-dotfiles
bash install.sh
```

Review pacman's prompts. The installer runs a full Arch upgrade with `sudo pacman -Syu --needed` and installs [the desktop packages](packages.txt) from the official repositories. It uses PipeWire, WirePlumber and power-profiles-daemon. Review any conflicts with existing audio or power management tools before accepting.

Reboot, then select **Hyprland** at login or run `start-hyprland` from a TTY. Press **Alt + Return** to open Kitty. If the session looks wrong, run `hyprctl configerrors`.

| Command | Use it when |
| --- | --- |
| `bash install.sh --dry-run` | Preview the package list and changed files without installing anything. |
| `bash install.sh --config-only` | Restore files and the Bash prompt without sudo, package upgrades, service changes or GTK settings. |
| `bash install.sh --portable` | Use preferred monitor modes and leave workspaces unpinned on different hardware. |

Flags can be combined. The default layout uses 1920×1080 at 144 Hz, with workspaces 1–3 on `eDP-1` and 4–6 on `HDMI-A-1`. To customize it, run `hyprctl monitors` and edit [monitors.lua](config/hypr/monitors.lua) and [workspaces.lua](config/hypr/workspaces.lua).

## What changes

- Files are copied into `~/.config`. You can move the clone afterward. The installer creates `~/Screenshots` and adds Starship initialization to `~/.bashrc` if absent. It uses the standard config directory and stops at symlinked config directories.
- The full install sets GTK to Adwaita-dark and requests dark mode. It enables NetworkManager, Bluetooth and power-profiles-daemon at boot if their respective packages were previously absent. Existing service choices stay in place.
- Hyprland starts Waybar, SwayNC, Hyprpaper and Cliphist. **Clipboard history stores copied text and images locally**, which can include sensitive data. Remove the two `wl-paste` startup lines in [hyprland.lua](config/hypr/hyprland.lua) to disable capture on the next login. Hypridle is configured but does not start automatically.
- Kitty, Wofi, Starship, btop, font rendering and nwg-displays settings are included. The Kitty config names SauceCodePro Nerd Font. The original machine uses the installed Noto Sans Mono fallback. [versions.txt](versions.txt) records the original package versions, including Hyprland 0.57.2. Arch installs current versions, so future updates may require adjustments.

This is a desktop snapshot. It excludes private shell customizations, clipboard contents, credentials, screenshots, personal apps, display manager configuration and hardware drivers.

### Backups

Before replacing files, the installer copies changed originals into a timestamped directory under `~/.local/state/hyprland-backups/`. The path is printed during installation. Keep these backups private because they can include your previous Bash settings.

To recover a previous file, copy its matching path from that directory back into your home. For example, from inside a backup directory, run `cp -a .config/hypr/hyprland.lua ~/.config/hypr/` if that file was backed up. Run `bash restore-gtk.sh` there to restore the previous GTK preferences after a full install. New files, package upgrades and service changes are outside the file backup.

## Controls

| Shortcut | Action |
| --- | --- |
| Alt + Return / D / E | Kitty / Wofi / Dolphin |
| Alt + C / M | Close window / exit Hyprland |
| Alt + H / J / K / L | Focus left / down / up / right |
| Alt + 1–0 | Switch workspace, add Shift to move a window |
| Alt + S | Toggle scratchpad, add Shift to send a window there |
| Alt + V / Space | Toggle floating / split direction |
| Alt + left / right drag | Move / resize |
| Super + Shift + S | Capture a region to `~/Screenshots` |
| Super + L / V | Lock / browse clipboard history |
| Three-finger horizontal swipe | Change workspace |

Click the Waybar palette to cycle wallpapers or right-click for a random one. Add more JPG or PNG files to `~/.config/hypr/wallpapers/`. Hyprpaper starts with the bundled image each session. Click CPU or RAM for btop. The battery button uses wlogout if installed separately.

## Check the restore

Run `bash tests/restore.sh` as a normal user with the dependencies installed. It uses a temporary home, simulates system changes, checks backups and repeat installs, and asks Hyprland to parse both layouts.
