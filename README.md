# Hyprland dotfiles

Stow repo for my Hyprland + Quickshell dotfiles Everything is under one folder so editors and Wakatime see a single project.

![Overview](https://cdn.hackclub.com/01a2293b-fdaa-78b3-8e7f-7686a6b63b78/full.png)

video Demo ![Demo](https://cdn.hackclub.com/01a2293f-5ca3-795c-a604-b8382b9e9816/recording.mp4)

**Features:**
- Top panel with:
    - Desktop switcher
        - Scroll to change desktop
    - Clock
        - Click to open "Widget" panel with app launcher or press META + SPACE
    - Tray icons
        - Right click to open tray menu
    - Quick panel button
        - Click to open empty quick panel

Demo: 

## filebase

```
dotfiles/
├── bootstrap.sh
├── fastfetch/
│   └── .config/
│       └── fastfetch/
│           └── config.jsonc
└── hyprland/
    └── .config/
        ├── hypr/
        │   ├── hyprland.lua
        │   ├── hyprpaper.conf
        │   ├── input.lua
        │   └── monitors.lua
        ├── quickshell/
        │   ├── shell.qml
        │   ├── AppResults.qml
        │   ├── AppSearchBar.qml
        │   ├── DesktopSwitcher.qml
        │   ├── LiquidNotifications.qml
        │   ├── LiquidPanel.qml
        │   ├── NotificationCard.qml
        │   ├── NotificationsService.qml
        │   ├── QuickPanel.qml
        │   ├── TrayMenu.qml
        │   └── shaders/
        │       ├── liquid.frag
        │       └── liquid.frag.qsb
        └── Unknown Organization/
            └── quickshell.conf
```

Each package mirrors `$HOME/.config`, so a file at
`hyprland/.config/hypr/hyprland.lua` is linked to `~/.config/hypr/hyprland.lua`,
and `fastfetch/.config/fastfetch/config.jsonc` is linked to
`~/.config/fastfetch/config.jsonc`.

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