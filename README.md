# Hyprland dotfiles
> Hyprland + Quickshell dots with a notch and live activities

Stow repo for my Hyprland + Quickshell dotfiles.

![Screenshot](docs/screenshot.png)

![Overview](docs/preview.gif)

[Demo / Release](https://github.com/maker-lukas/dotfiles/releases/latest)

**Features:**
- Notch at the top of the screen:
    - Clock (click to open the app launcher, or press SUPER + SPACE)
    - Media player that shows while music is playing, with the clock and a cava visualizer
    - Expanded media view with controls, progress dragging, clickable title/artist links
    - Keyboard controls in the media view: SPACE toggles playback, ESC closes
    - App launcher with fuzzy search, keyboard navigation (arrow keys, Enter to launch, ESC to close), and providers for:
        - Applications (name, description, and keywords)
        - System commands (lock, suspend, restart, shutdown, `brightness N%`, `volume N%`)
        - Calculator made with `qalc` (Enter copies the result to the clipboard)
        - Do Not Disturb toggle for notifications
    - Volume HUD that appears on volume changes, with click/drag adjustment, mute toggle
    - Notification popups with app icon/avatar, summary and body, timestamp, left click to use the default action, and right click to dismiss
- System tray in the top-right corner
    - Shows tray icons
    - Left click activates an item, right click (or menu-only items) opens its menu with submenu support
- Workspace switcher in the top left corner
    - Active workspace shows as a pill
    - Click or scroll to switch desktops

## Requirements

- Hyprland 0.57+ (the config uses the Lua config format)
- Quickshell (`quickshell` / `qs`)
- GNU Stow
- hyprpaper
- cava (for the media visualizer)
- PipeWire + WirePlumber (`wpctl` for the volume HUD and media keys)
- Inter font, bundled at
  `hyprland/.config/quickshell/ui/fonts/Inter.ttf` and loaded by Quickshell,
  so no system install is required. Install `ttf-inter` as well if you want it
  available system-wide.

Optional, used by launcher providers and keybinds:

- `qalc` (calculator provider)
- `wl-clipboard` (`wl-copy`, to copy calculator results)
- `brightnessctl` (brightness keys and launcher commands)
- `playerctl` (media keys)
- `ghostty`, `dolphin`, and `hyprlauncher` (default terminal, file manager,
  and menu bound in `hyprland.lua` change the variables at the top of the
  file if you use different apps)

## Install

```sh
git clone https://github.com/maker-lukas/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

`bootstrap.sh` stows every package into `$HOME`. Make sure the target files
don't already exist (or move them into the repo first, see
[Adding a config](#adding-a-config)).

Other modes:

```sh
./bootstrap.sh restow
./bootstrap.sh unlink
./bootstrap.sh dry-run
```

Or run Stow directly:

```sh
cd ~/dotfiles
stow --target="$HOME" --verbose hyprland
```

## Starting the shell

Log in to Hyprland (from a TTY run `Hyprland`, or pick the Hyprland session in
your display manager). `hyprland.lua` automatically starts `qs` (Quickshell)
and `hyprpaper` on login.

If you're already inside Hyprland after stowing:

```sh
hyprctl reload
```

Or start the pieces manually:

```sh
qs &
hyprpaper &
```

The wallpaper is bundled in the repo at `hyprland/.config/hypr/wallpaper.jpg`
(stowed to `~/.config/hypr/wallpaper.jpg`) and referenced from
`hyprpaper.conf`. Swap that file or edit the config to use your own image.

## Keybinds

`SUPER` is the Windows/Super key.

| Keybind | Action |
| --- | --- |
| `SUPER + SPACE` | Toggle the notch app launcher |
| `SUPER + T` | Open terminal (ghostty) |
| `SUPER + Q` | Close focused window |
| `SUPER + 1..0` | Switch to desktop N (numbered by position, skipping empty desktops) |
| `SUPER + SHIFT + 1..0` | Move focused window to desktop N |
| `SUPER + Scroll` | Cycle through occupied workspaces |

In the notch media view, `SPACE` toggles playback and `ESC` closes it. In the
launcher, arrow keys navigate, `Enter` launches, and `ESC` closes.

## Adding a config

1. Move the real file from `~/.config/...` into the matching path inside
   `hyprland/.config/...` (don't copy it — Stow needs the original gone).
2. Run `./bootstrap.sh restow`.
3. Commit.

If Stow complains about an existing file, that file wasn't moved out of the
way. Move it into the repo first.

## File tree

```
dotfiles/
├── bootstrap.sh
├── docs/
│   ├── preview.gif
│   └── screenshot.png
├── fastfetch/
│   └── .config/
│       └── fastfetch/
│           ├── config.jsonc
│           └── helpers.lua
├── hyfetch/
│   └── .config/
│       └── hyfetch.json
└── hyprland/
    └── .config/
        ├── hypr/
        │   ├── hyprland.lua
        │   ├── hyprpaper.conf
        │   ├── input.lua
        │   ├── monitors.lua
        │   └── wallpaper.jpg
        └── quickshell/
            ├── assets/
            │   └── cava.conf
            ├── modules/
            │   ├── notch/
            │   │   ├── providers/
            │   │   │   ├── Apps.qml
            │   │   │   ├── Calc.qml
            │   │   │   ├── Commands.qml
            │   │   │   └── DoNotDisturb.qml
            │   │   ├── Clock.qml
            │   │   ├── Fuzzy.js
            │   │   ├── IdleView.qml
            │   │   ├── LauncherView.qml
            │   │   ├── MediaCompact.qml
            │   │   ├── MediaView.qml
            │   │   ├── MediaVisualizer.qml
            │   │   ├── Notch.qml
            │   │   ├── NotchShape.qml
            │   │   ├── NotificationPopup.qml
            │   │   ├── NowPlaying.qml
            │   │   └── VolumeHud.qml
            │   ├── tray/
            │   │   ├── Tray.qml
            │   │   ├── TrayMenu.qml
            │   │   └── TrayPanelShape.qml
            │   └── workspaces/
            │       ├── DockShape.qml
            │       ├── WorkspaceDots.qml
            │       └── WorkspacePill.qml
            ├── services/
            │   ├── Audio.qml
            │   ├── Media.qml
            │   └── Notifications.qml
            ├── ui/
            │   ├── components/
            │   │   ├── Icon.qml
            │   │   ├── MediaButton.qml
            │   │   └── StaggeredFade.qml
            │   ├── fonts/
            │   │   ├── GoogleSansFlex.ttf
            │   │   ├── Inter.ttf
            │   │   ├── Inter-OFL.txt
            │   │   └── LICENSE
            │   ├── Accent.qml
            │   ├── Fonts.qml
            │   ├── Theme.qml
            │   └── qmldir
            └── shell.qml
```

Each package mirrors `$HOME/.config`, so a file at
`hyprland/.config/hypr/hyprland.lua` is linked to `~/.config/hypr/hyprland.lua`,
and `fastfetch/.config/fastfetch/config.jsonc` is linked to
`~/.config/fastfetch/config.jsonc`. Single files work the same way:
`hyfetch/.config/hyfetch.json` is linked to `~/.config/hyfetch.json`.

Hyprland 0.57+ reads `hyprland.lua` and ignores `hyprland.conf`, so there is
intentionally no `hyprland.conf` in this repo.

---

Made by Lukas with <3