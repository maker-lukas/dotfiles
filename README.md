# Hyprland dotfiles (old version)
> Gnome inspired Hyprland + Quickshell dots

Stow repo for my Hyprland + Quickshell dotfiles. Everything is under one folder so editors and Wakatime see a single project.

This is the legacy version, kept on the `old` branch. The current version lives on `master`.

![Screenshot](docs/screenshot.png)

Video [Demo](https://cdn.hackclub.com/01a24e92-99a6-7687-990d-c44d78a363c2/recording.mp4)

**Features:**
- Top panel with:
    - Desktop switcher
        - Scroll to change desktop
    - Clock
        - Click to open "Widget" panel with app launcher or press SUPER + SPACE
    - Tray icons
        - Right click to open tray menu
    - Quick panel button
        - Click to open quick settings it includes
            - 3 buttons for various settings/options
            - 2 sliders, Volume and Brightness can be changed by dragging or using the scroll wheel (Both are wired up to the actual CTL)
            - 6 buttons for other various options: wifi, bluetooth, DND, power profile, night light, unused spot
- Notification cards that spring out of the bar, with history kept by `NotificationsService.qml`
- Screenshot tool opened with Print Screen or screenshot button from Quick Panel (only visual panel)

## Requirements

- Hyprland 0.57+ (the config uses the Lua config format)
- Quickshell (`quickshell` / `qs`)
- GNU Stow
- hyprpaper
- Inter font, e.g. the `ttf-inter` package (not bundled on this branch)
- PipeWire + WirePlumber (`wpctl` for the quick panel volume slider and media keys)
- `brightnessctl` (quick panel brightness slider and brightness keys)
- Qt 6 5Compat module (`qt6-5compat`) for `Qt5Compat.GraphicalEffects`

Optional, used by keybinds and the launcher:

- `ghostty` (terminal), `dolphin` (file manager), and `hyprlauncher` (menu) — change the variables at the top of `hyprland.lua` if you use different apps
- `playerctl` (media keys)
- `hyprshutdown` (logout keybind; falls back to `hyprctl dispatch exit`)

## Install

```sh
git clone -b old https://github.com/maker-lukas/dotfiles.git ~/dotfiles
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

The wallpaper is bundled in the repo at `hyprland/.config/hypr/wallpaper.png`
(stowed to `~/.config/hypr/wallpaper.png`) and referenced from
`hyprpaper.conf`. Swap that file or edit the config to use your own image.

## Keybinds

`SUPER` is the Windows/Super key.

| Keybind | Action |
| --- | --- |
| `SUPER + SPACE` | Toggle the app launcher / widget panel |
| `SUPER + T` | Open terminal (ghostty) |
| `SUPER + Q` | Close focused window |
| `SUPER + M` | Exit Hyprland (`hyprshutdown` if installed) |
| `SUPER + E` | Open file manager (dolphin) |
| `SUPER + R` | Open menu (hyprlauncher) |
| `SUPER + V` | Toggle floating window |
| `SUPER + P` | Toggle pseudo tile |
| `SUPER + J` | Toggle split (dwindle) |
| `SUPER + 1..0` | Switch to desktop N (numbered by position, skipping empty desktops) |
| `SUPER + SHIFT + 1..0` | Move focused window to desktop N |
| `SUPER + S` | Toggle special workspace (`magic`) |
| `SUPER + SHIFT + S` | Move focused window to special workspace |
| `SUPER + Arrow keys` | Move focus left/right/up/down |
| `SUPER + Scroll` | Cycle through occupied workspaces |
| `SUPER + LMB drag` | Move window |
| `SUPER + RMB drag` | Resize window |
| `Print` | Open screenshot tool |
| `3-finger horizontal swipe` | Switch workspace |
| `XF86Audio*` | Volume / mic mute / media playback (wpctl, playerctl) |
| `XF86MonBrightness*` | Brightness up/down (brightnessctl) |

Panel interactions:

- Click the clock to open the widget/app launcher; type to search, `Enter` launches, `ESC` closes.
- Scroll on the desktop switcher to change desktop.
- Left click a tray icon to activate it, right click to open its menu.
- In the quick panel, drag or scroll the volume/brightness sliders and press `ESC` to close.
- Left click a notification card for its default action; use its action buttons or the `×` button to dismiss it.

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
│   └── screenshot.png
├── fastfetch/
│   └── .config/
│       └── fastfetch/
│           └── config.jsonc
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
        │   └── wallpaper.png
        ├── quickshell/
        │   ├── assets/
        │   │   └── icons/
        │   │       ├── screenshot-ui-area-symbolic.svg
        │   │       ├── screenshot-ui-display-symbolic.svg
        │   │       └── screenshot-ui-window-symbolic.svg
        │   ├── AppResults.qml
        │   ├── AppSearchBar.qml
        │   ├── BottomPanel.qml
        │   ├── DesktopSwitcher.qml
        │   ├── IconCircleButton.qml
        │   ├── LiquidNotifications.qml
        │   ├── LiquidPanel.qml
        │   ├── NotificationCard.qml
        │   ├── NotificationsService.qml
        │   ├── QuickPanel.qml
        │   ├── TrayMenu.qml
        │   ├── shell.qml
        │   └── shaders/
        │       ├── liquid.frag
        │       └── liquid.frag.qsb
        └── Unknown Organization/
            └── quickshell.conf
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
