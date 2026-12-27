<h1 align="center">Gruvbox on Hyprland</h1>

<p align="center">
  Arch Linux · Hyprland Lua · Erdtree wallpaper<br>
  <a href="#gallery">Gallery</a> &nbsp;·&nbsp;
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="#shortcuts">Shortcuts</a> &nbsp;·&nbsp;
  <a href="#customize">Customize</a>
</p>

[![Full desktop with Waybar, a translucent Kitty terminal running Fastfetch, and the SwayNC control center framing the golden Erdtree](docs/screenshots/desktop.webp)](docs/screenshots/desktop.webp)

<p align="center"><kbd>Alt</kbd> + <kbd>Enter</kbd> opens Kitty &nbsp;·&nbsp; <kbd>Super</kbd> + <kbd>N</kbd> opens the control center</p>

## Gallery

Click any screenshot for the full image. These are captures of the config running in a separate Hyprland session with sample folders, launcher entries and notifications. I ran Fastfetch for the preview. The installer leaves your Fastfetch setup alone.

<table>
  <tr>
    <td width="50%"><a href="docs/screenshots/wofi.webp"><img src="docs/screenshots/wofi.webp" alt="Wofi launcher with two columns of app icons and an orange selection"></a><br><b>Wofi</b> · Alt + D</td>
    <td width="50%"><a href="docs/screenshots/dolphin.webp"><img src="docs/screenshots/dolphin.webp" alt="Dolphin file manager with warm cream labels, a dark sidebar and a grid of project folders"></a><br><b>Dolphin</b> · Alt + E</td>
  </tr>
  <tr>
    <td><a href="docs/screenshots/kitty.webp"><img src="docs/screenshots/kitty.webp" alt="The Gruvbox terminal palette, Arch logo and Starship prompt in Kitty"></a><br><b>Kitty</b> · Alt + Enter</td>
    <td><a href="docs/screenshots/btop.webp"><img src="docs/screenshots/btop.webp" alt="CPU and memory graphs in btop over the blurred wallpaper"></a><br><b>btop</b> · Click CPU or RAM in Waybar</td>
  </tr>
  <tr>
    <td><a href="docs/screenshots/waybar.webp"><img src="docs/screenshots/waybar.webp" alt="Unobstructed Erdtree desktop with three floating Waybar sections"></a><br><b>Waybar</b> · Super + W picks a wallpaper</td>
    <td><a href="docs/screenshots/hyprlock.webp"><img src="docs/screenshots/hyprlock.webp" alt="Hyprlock with a large clock, date and password field over a blurred Erdtree"></a><br><b>Hyprlock</b> · Super + L</td>
  </tr>
</table>

<table>
  <tr>
    <td width="66%"><a href="docs/screenshots/wlogout.webp"><img src="docs/screenshots/wlogout.webp" alt="Power menu with Lock, Sleep, Log out, Restart and Shut down"></a><br><b>wlogout</b> · Super + Shift + E</td>
    <td width="34%"><a href="docs/screenshots/swayosd.webp"><img src="docs/screenshots/swayosd.webp" alt="SwayOSD volume indicator in gold and cream"></a><br><b>SwayOSD</b> · Media keys</td>
  </tr>
</table>

## Install

Start with Arch Linux, working graphics drivers, internet access, Git and a regular user with sudo access. Run these commands as that user, preferably from a TTY outside Hyprland.

```bash
git clone https://github.com/SuhasBajracharya/hyprland-dotfiles.git
cd hyprland-dotfiles
bash install.sh
```

**On different hardware**, use `bash install.sh --portable` for the last command. The default layout targets a 1920×1080 laptop at 144 Hz, with workspaces 1–3 on `eDP-1` and 4–6 on `HDMI-A-1`.

The installer runs **a full Arch upgrade** with `sudo pacman -Syu --needed`. Review pacman's prompts, especially conflicts with existing audio or power management tools. It backs up changed files under `~/.local/state/hyprland-backups/`.

Reboot and select **Hyprland** at login, or run `start-hyprland` from a TTY. Press **Alt + Enter** to open Kitty. Run `hyprctl configerrors` to check the config.

| Option | What it does |
| --- | --- |
| `--dry-run` | Preview packages and static file changes. Skips theme generation and downloads. |
| `--config-only` | Refresh configs and generated themes with dependencies already installed. Skips sudo, downloads, the wlogout build, service changes and GSettings. |
| `--portable` | Use preferred display modes and leave workspaces unpinned. |

Combine flags as needed, for example `bash install.sh --config-only --portable`.

**Clipboard privacy** · Cliphist stores copied text and images locally. To disable capture at the next login, remove the two `wl-paste` startup lines from [hyprland.lua](config/hypr/hyprland.lua).

<details>
<summary><strong>Packages, startup services and theme changes</strong></summary>

- [install.sh](install.sh) installs [Arch packages](packages.txt), including PipeWire, WirePlumber and power-profiles-daemon. It enables NetworkManager, Bluetooth and power-profiles-daemon at boot if their packages were previously absent.
- [The extras script](scripts/extras.sh) downloads [Bibata Modern Classic 2.0.7](https://github.com/ful1e5/Bibata_Cursor/releases/tag/v2.0.7) and builds [wlogout 1.2.2](https://github.com/ArtsyMacaw/wlogout/tree/1.2.2) as your user. It verifies the SHA-256 of both archives before unpacking them.
- Files go into `~/.config`, `~/.local/share` and `~/.local/bin`. You can move the clone afterward. The installer creates `~/Screenshots` and adds Starship initialization to `~/.bashrc` if absent. It expects the standard config directory and stops at symlinked config directories.
- The full install selects Gruvbox for GTK 3/4, Gruvbox-Papirus icons and the Bibata cursor. Some libadwaita apps manage their own colors. Qt 6 uses qt6ct, a recolored Kvantum KvGnomeDark theme and a KDE palette. Dolphin explicitly selects Gruvbox for readable file labels.
- Hyprland starts Waybar, SwayNC, SwayOSD, Hyprpaper, Cliphist and the KDE authentication agent. Hypridle is configured but does not start automatically.
- [versions.txt](versions.txt) records the package versions used here, including Hyprland 0.57.2. Arch installs current versions. Kitty names SauceCodePro Nerd Font and uses the installed Noto Sans Mono fallback on the original machine.

</details>

<details>
<summary><strong>Recover previous files or check the restore</strong></summary>

The installer prints the timestamped backup directory before replacing files. Keep it private because it can include your previous Bash settings.

From inside a backup directory, copy a saved file to its matching path. For example, run `cp -a .config/hypr/hyprland.lua ~/.config/hypr/` if that file was backed up. Run `bash restore-gtk.sh` there to restore previous GTK preferences after a full install. File backups do not undo newly created files, package upgrades or service changes.

To check the installer, run `bash tests/restore.sh` as a normal user with the dependencies installed. It uses a temporary home, downloads the pinned archives, builds wlogout, simulates privileged operations and tests backups, repeat installs and both display layouts.

</details>

## Shortcuts

**Alt** is the main modifier. **Super** is the Windows key.

| Keys | Action |
| --- | --- |
| Alt + Enter / D / E | Open Kitty / Wofi / Dolphin |
| Alt + C / M | Close the window / exit Hyprland |
| Alt + H / J / K / L | Focus left / down / up / right |
| Alt + 1–0 | Switch workspace. Add Shift to move the window there. |
| Alt + S | Toggle the scratchpad. Add Shift to send a window there. |
| Alt + V / Space | Toggle floating / split direction |
| Alt + left / right drag | Move / resize |
| Super + Shift + S | Capture a region to `~/Screenshots` |
| Super + V | Browse clipboard history |
| Super + N / W | Open the control center / wallpaper picker |
| Super + L | Lock the screen |
| Super + Shift + E | Open the power menu |
| Three-finger horizontal swipe | Change workspace |

Click the Waybar bell to open the control center or right-click it for Do Not Disturb. The battery opens the power menu. Logout, restart and shutdown ask for confirmation.

## Customize

| Change | Start here |
| --- | --- |
| Keybindings, borders, blur and animations | [Hyprland Lua](config/hypr/hyprland.lua) |
| Displays and workspace assignments | [Monitors](config/hypr/monitors.lua) · [Workspaces](config/hypr/workspaces.lua) |
| Bar modules, colors and spacing | [Waybar config](config/waybar/config) · [CSS](config/waybar/style.css) |
| Launcher, control center and volume display | [Wofi](config/wofi/style.css) · [SwayNC](config/swaync/style.css) · [SwayOSD](config/swayosd/style.css) |
| Terminal colors and prompt | [Kitty](config/kitty/kitty.conf) · [Starship](config/starship.toml) |
| Qt colors, folder icons and GTK styling | [Theme generator](scripts/theme.py) · [GTK theme](share/themes/Gruvbox) |
| Desktop and lock screen | [Erdtree wallpaper](config/hypr/wallpapers/erdtree.jpg) · [Hyprpaper](config/hypr/hyprpaper.conf) · [Hyprlock](config/hypr/hyprlock.conf) |

Add JPG or PNG files to `~/.config/hypr/wallpapers/`. Click the Waybar palette to cycle, right-click for a random image or middle-click to choose. Hyprpaper starts each session with Erdtree. The lock screen has its own background setting.

For brightness controls, the theme generator selects the first available backlight. If your laptop needs another device, edit `~/.config/swaync/config.json`.

[Original desktop snapshot](https://github.com/SuhasBajracharya/hyprland-dotfiles/tree/a2ffa11) · [Back to gallery](#gallery)
