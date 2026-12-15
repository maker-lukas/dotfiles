# Hyprland dotfiles
> Gnome inspired Hyprland + Quickshell dots

Stow repo for my Hyprland + Quickshell dotfiles. Everything is under one folder so editors and Wakatime see a single project.

![Overview](https://cdn.hackclub.com/01a24e44-7d57-7308-a349-fb0fe86d0d68/full.png)

Video [Demo](https://cdn.hackclub.com/01a24e92-99a6-7687-990d-c44d78a363c2/recording.mp4)

**Features:**
- Top panel with:
    - Desktop switcher
        - Scroll to change desktop
    - Clock
        - Click to open "Widget" panel with app launcher or press META + SPACE
    - Tray icons
        - Right click to open tray menu
    - Quick panel button
        - Click to open quick settings it includes
            - 3 buttons for various settings/options
            - 2 sliders, Volume and Brightness can be changed by dragging or using the scroll wheel (Both are wired up to the actual CTL)
            - 6 buttons for other various options: wifi, bluetooth, DND, power profile, night light, unused spot
- Screenshot tool opened with Print Screen or screenshot button from Quick Panel (only visual panel)

## File tree

```
dotfiles/
├── bootstrap.sh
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
        │   └── monitors.lua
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

## Install

```sh
cd ~/dotfiles
./bootstrap.sh
```

Other modes:

```sh
./bootstrap.sh restow
./bootstrap.sh unlink
```

Or run Stow directly:

```sh
cd ~/dotfiles
stow --target="$HOME" --verbose hyprland
```

## Adding a config

1. Move the real file from `~/.config/...` into the matching path inside
   `hyprland/.config/...` (don't copy it — Stow needs the original gone).
2. Run `./bootstrap.sh restow`.
3. Commit.

If Stow complains about an existing file, that file wasn't moved out of the
way. Move it into the repo first.

---

Made by Lukas with <3