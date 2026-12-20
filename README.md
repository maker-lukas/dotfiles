# Hyprland dotfiles
> Hyprland + Quickshell dots with a notch and live activities

Stow repo for my Hyprland + Quickshell dotfiles.

![Overview](https://cdn.hackclub.com/01a24e44-7d57-7308-a349-fb0fe86d0d68/full.png)

Video [Demo](https://cdn.hackclub.com/01a24e92-99a6-7687-990d-c44d78a363c2/recording.mp4)

**Features:**
- Notch at the top of the screen:
    - Clock (click to open the app launcher, or press SUPER + SPACE)
    - Compact media player that appears while music is playing, with the clock and a live cava visualizer
    - Expanded media view with artwork, controls, progress scrubbing, clickable title/artist links, and the visualizer morphing between compact and expanded layouts
    - Keyboard controls in the media view: SPACE toggles playback, ESC closes
    - App launcher with search, keyboard navigation (arrow keys, Enter to launch, ESC to close)
- Workspace dots in the top-left corner
    - Active workspace expands into a pill
    - Click or scroll to switch desktops

## File tree

```
dotfiles/
├── bootstrap.sh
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
        │   └── monitors.lua
        └── quickshell/
            ├── assets/
            │   └── cava.conf
            ├── modules/
            │   ├── notch/
            │   │   ├── Clock.qml
            │   │   ├── DummyView.qml
            │   │   ├── IdleView.qml
            │   │   ├── LauncherView.qml
            │   │   ├── MediaCompact.qml
            │   │   ├── MediaView.qml
            │   │   ├── MediaVisualizer.qml
            │   │   ├── Notch.qml
            │   │   ├── NotchShape.qml
            │   │   └── NowPlaying.qml
            │   └── workspaces/
            │       ├── DockShape.qml
            │       ├── WorkspaceDots.qml
            │       └── WorkspacePill.qml
            ├── services/
            │   └── Media.qml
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