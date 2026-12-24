<p align="center">
    <img alt="cyri - a cascading compositor" src="resources/cyri-readme-hero.svg" width="1200">
</p>
<p align="center">
    <a href="https://github.com/ekahPruthvi/cyri/issues"><img alt="GitHub Issues" src="https://img.shields.io/github/issues/ekahPruthvi/cyri?logo=github"></a>
    <a href="https://github.com/ekahPruthvi/cyri/blob/main/LICENSE"><img alt="GitHub License" src="https://img.shields.io/github/license/ekahPruthvi/cyri"></a>
    <a href="https://github.com/ekahPruthvi/cyri/releases"><img alt="GitHub Release" src="https://img.shields.io/github/v/release/ekahPruthvi/cyri?logo=github"></a>
</p>

<p align="center">
    <a href="https://ekahPruthvi.github.io/cyri/Getting-Started.html">Getting Started</a> | <a href="https://ekahPruthvi.github.io/cyri/Configuration%3A-Introduction.html">Configuration</a> | <a href="https://ekahPruthvi.github.io/cyri/Workspaces.html">Workspaces</a> | <a href="https://ekahPruthvi.github.io/cyri/Floating-Windows.html">Floating Windows</a>
</p>

## About

Cyri is a cascading compositor for Wayland, built around scrollable tiling and cascading floating windows.
Windows are arranged in columns on an infinite strip going to the right.
Opening a new window never causes existing windows to resize.

Every monitor has its own separate window strip.
Windows can never "overflow" onto an adjacent monitor.

Each monitor has two fixed workspaces arranged vertically:

- **Workspace 1** holds floating windows.
- **Workspace 2** holds tiled windows.

New floating windows open in workspace 1, unless they are dialogs with a parent window, which open in their parent's workspace.
New tiled and fullscreen windows open in workspace 2.
Switching a window between floating and tiled moves it to the matching workspace.
Named workspaces and dynamic workspaces are not supported, and workspace reordering and moving workspaces between monitors have no effect.

New floating windows open in a cascade. The first one opens near the top-right corner of the working area, and each next one moves diagonally down and left by 30 logical pixels.
When a window reaches the edge, the next one starts again from the top-left corner.
Floating windows live in an invisible fullscreen-width column at the right end of the scrolling strip, after all tiled columns.
The view scrolls to and from that column like it scrolls between tiled columns.

<table width="100%">
    <tr>
        <td colspan="2" align="center"><img src="resources/screenshots/notification.png" alt="Notification bar"></td>
    </tr>
    <tr>
        <td align="center"><img src="resources/screenshots/show-desktop.png" alt="Show desktop"></td>
        <td align="center"><img src="resources/screenshots/cascading.png" alt="Cascading windows"></td>
    </tr>
</table>

Cyri is based on [niri](https://github.com/YaLTeR/niri) by [YaLTeR](https://github.com/YaLTeR).

## Features

- Built from the ground up for scrollable tiling
- Cascading floating windows with their own invisible fullscreen-width column at the right end of the strip
- Two fixed workspaces per monitor: workspace 1 for floating windows and workspace 2 for tiled windows
- An [Overview](https://ekahPruthvi.github.io/cyri/Overview.html) that zooms out workspaces and windows
- [Tabs](https://ekahPruthvi.github.io/cyri/Tabs.html) to group windows into columns
- Configurable layout: gaps, borders, struts, window sizes, focus ring, tab indicator, and shadows
- [Gradient borders](https://ekahPruthvi.github.io/cyri/Configuration%3A-Layout.html#gradients) with Oklab and Oklch support
- [Background blur and xray effects](https://ekahPruthvi.github.io/cyri/Window-Effects.html) for windows and layer-shell surfaces
- [Animations](https://ekahPruthvi.github.io/cyri/Configuration%3A-Animations.html) with support for [custom shaders](https://ekahPruthvi.github.io/cyri/Configuration%3A-Animations.html#custom-shaders)
- Built-in screenshot UI and screencasting through `xdg-desktop-portal-gnome`
    - [Block out](https://ekahPruthvi.github.io/cyri/Configuration%3A-Window-Rules.html#block-out-from) sensitive windows and layer surfaces from screencasts
    - [Dynamic cast target](https://ekahPruthvi.github.io/cyri/Screencasting.html#dynamic-screencast-target) that can change what it shows while running
- Touchpad, mouse, touchscreen, and tablet gestures
- [IPC](https://ekahPruthvi.github.io/cyri/IPC.html) with `cyri msg` and an event stream
- [Xwayland integration](https://ekahPruthvi.github.io/cyri/Xwayland.html#using-xwayland-satellite) through xwayland-satellite
- Live-reloading config with `include` support
- Works with [screen readers](https://ekahPruthvi.github.io/cyri/Accessibility.html)

## Installation

### Dependencies

Install the build dependencies for your distribution:

- Ubuntu 24.04:

    ```sh
    sudo apt-get install -y gcc clang libudev-dev libgbm-dev libxkbcommon-dev libegl1-mesa-dev libwayland-dev libinput-dev libdbus-1-dev libsystemd-dev libseat-dev libpipewire-0.3-dev libpango1.0-dev libdisplay-info-dev
    ```

- Fedora:

    ```sh
    sudo dnf install gcc libudev-devel libgbm-devel libxkbcommon-devel wayland-devel libinput-devel dbus-devel systemd-devel libseat-devel pipewire-devel pango-devel cairo-gobject-devel clang libdisplay-info-devel
    ```

Install the latest stable Rust from https://rustup.rs/, then build cyri:

```sh
cargo build --release
```

### Setup scripts

The `scripts/` folder has helper scripts for installing, updating and removing cyri.
They install files under `/usr/local`.
Run them as your normal user, not as root. They ask for sudo when needed.

- `./scripts/setup-cyri-session.sh [--dark|--light] [--theme NAME] [--binary PATH] [--skip-build] [--skip-packages]`
  First-time setup. Builds cyri, installs cyri, `cyri-session`, the display manager entry, icons, portals config and systemd/dinit units. Installs portal packages, sets the GSettings color scheme and GTK theme, and writes GTK 3 and GTK 4 `settings.ini` files.
- `./scripts/update-cyri.sh [--binary PATH] [--skip-build]`
  Updates after a code change. Rebuilds cyri and installs the cyri files under `/usr/local`. It does not touch packages, themes or GTK settings.
- `./scripts/uninstall-cyri.sh [--keep-config] [--dry-run]`
  Removes cyri from user files and system-wide paths, including old install paths. `--dry-run` lists what it would remove and changes nothing. `--keep-config` keeps `~/.config/cyri` and `~/.local/share/cyri`.

Log out and back in after you run any script so the session loads the changes.

See the [Getting Started](https://ekahPruthvi.github.io/cyri/Getting-Started.html) page for manual installation and post-install setup.

### Configuration

Cyri loads its config from `/var/lib/cynager/niri/config.kdl`.
If this file is missing, cyri uses `/tmp/cyri.kdl` instead and creates it with the default config if it does not exist yet.
Use `--config <path>`, `-c <path>`, or the `CYRI_CONFIG` environment variable to use a different file.
`CYRI_CONFIG` is ignored when it is empty, and `--config` takes precedence over `CYRI_CONFIG`.
The config is live-reloaded when you save it, and `cyri validate` checks it for errors.

See the [configuration introduction](https://ekahPruthvi.github.io/cyri/Configuration%3A-Introduction.html) for all options.

### Xwayland

Cyri integrates with [xwayland-satellite](https://github.com/Supreeeme/xwayland-satellite) out of the box when it is installed and available in `$PATH`.
Cyri creates the X11 sockets, sets `DISPLAY`, and starts xwayland-satellite when an X11 client connects.
See the [Xwayland page](https://ekahPruthvi.github.io/cyri/Xwayland.html#using-xwayland-satellite) for details.

## Status

Cyri is built for day-to-day use and does most things expected of a Wayland compositor.
Follow the instructions on the [Getting Started](https://ekahPruthvi.github.io/cyri/Getting-Started.html) page.
Grab a desktop shell like [Dux Modular Shell] or [Noctalia] (or build a more traditional setup): cyri by itself is not a complete desktop environment.

Here are some points you may have questions about:

- **Multi-monitor**: yes, and mixed DPI works. Every monitor has its own window strip and its own two fixed workspaces.
- **Fractional scaling**: yes, and all cyri UI stays pixel-perfect.
- **NVIDIA**: works, with a documented driver workaround for high VRAM usage.
- **Floating windows**: yes. They open in a cascade, live in workspace 1 by default, and can be toggled with `toggle-window-floating`.
- **Input devices**: cyri supports tablets, touchpads, touchscreens, and mice. You can map a tablet to a specific monitor, or use [OpenTabletDriver].
- **Wlr protocols**: cyri supports most important protocols like layer-shell, gamma-control, and screencopy. Check [wayland.app](https://wayland.app) at the bottom of each protocol's page.
- **Xwayland**: integrated via xwayland-satellite when installed.

## Scripts and files

The `scripts/` folder contains the setup, update, and uninstall scripts described above.

Manual installation uses these file locations when packaging cyri:

| File | Destination |
| ---- | ----------- |
| `target/release/cyri` | `/usr/local/bin/` |
| `resources/cyri-session` | `/usr/local/bin/` |
| `resources/cyri.desktop` | `/usr/local/share/wayland-sessions/` |
| `resources/cyri-portals.conf` | `/usr/local/share/xdg-desktop-portal/` |
| `resources/cyri.service` (systemd) | `/usr/local/lib/systemd/user/` |
| `resources/cyri-shutdown.target` (systemd) | `/usr/local/lib/systemd/user/` |
| `resources/dinit/cyri` (dinit) | `/usr/local/lib/dinit.d/user/` |
| `resources/dinit/cyri.target` (dinit) | `/usr/local/lib/dinit.d/user/` |
| `resources/rs.bxt.cyri.desktop` | `/usr/local/share/applications/` |
| `resources/cyri.png` | `/usr/local/share/icons/hicolor/256x256/apps/` |
| `resources/cyri.svg` | `/usr/local/share/icons/hicolor/scalable/apps/` |

The [Packaging cyri](https://ekahPruthvi.github.io/cyri/Packaging-cyri.html) page has the full packaging guide.

## Contributing

If you'd like to help with cyri, there are plenty of both coding- and non-coding-related ways to do so.
See [CONTRIBUTING.md](https://github.com/ekahPruthvi/cyri/blob/main/CONTRIBUTING.md) for an overview.
The documentation source is in `docs/wiki/`, and the site is built with MkDocs. See [Documenting cyri](https://ekahPruthvi.github.io/cyri/Development%3A-Documenting-cyri.html).

## Inspiration

Cyri is heavily inspired by [PaperWM], which implements scrollable tiling on top of GNOME Shell.
One reason for writing a separate compositor is to separate monitors properly.
As a GNOME Shell extension, PaperWM has to work against Shell's global window coordinate space to prevent windows from overflowing.

Cyri is based on [niri](https://github.com/YaLTeR/niri) by [YaLTeR](https://github.com/YaLTeR).

## Contact

Report bugs, documentation issues, and feature requests on [GitHub Issues](https://github.com/ekahPruthvi/cyri/issues).

[PaperWM]: https://github.com/paperwm/PaperWM
[karousel]: https://github.com/peterfajdiga/karousel
[papersway]: https://spwhitton.name/tech/code/papersway/
[Paneru]: https://github.com/karinushka/paneru
[PaperWM.spoon]: https://github.com/mogenson/PaperWM.spoon
[OpenTabletDriver]: https://opentabletdriver.net/
[Dux Modular Shell]: https://duxlabs.dev/
[Noctalia]: https://noctalia.dev/
