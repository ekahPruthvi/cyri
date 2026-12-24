## Quick start

The recommended way to build and install cyri is to use the setup script from the repository root.
Install the build dependencies from the [Building](#building) section first, then run the script as your normal user:

```sh
cargo build --release
./scripts/setup-cyri-session.sh
```

The script installs cyri, `cyri-session`, the display manager entry, icons, portals config, and systemd or dinit units under `/usr/local`.
It also installs portal packages and sets up dark or light mode for GTK.
Use `--dark` or `--light` to pick the color scheme, `--theme NAME` to pick a GTK theme, `--binary PATH` to install an existing binary, and `--skip-build` or `--skip-packages` to skip those steps.

After running the script, log out, choose Cyri in your display manager, and log back in.
Or, if not using a display manager, run `cyri-session` on a TTY.

Cyri loads its config from `/var/lib/cynager/niri/config.kdl`.
If that file is missing, cyri uses `/tmp/cyri.kdl` and creates it with the default config if it does not exist yet.
The default config starts Waybar, so you might get two bars on screen.
To fix this, stop Waybar with `pkill waybar`, then edit your config and delete the `spawn-at-startup "waybar"` line.

You can update after a code change with `./scripts/update-cyri.sh`, and remove cyri with `./scripts/uninstall-cyri.sh`.

Check the Dux Modular Shell's [compositor setup page](https://duxlabs.dev/docs/dms/compositors#cyri-configuration) to learn how to configure DMS-specific binds and other cyri integrations.

## Slower and more considered start

Cyri is built from this repository; see the [Building](#building) section to compile cyri yourself and the [Packaging cyri](./Packaging-cyri.md) page if you want to package it.
You can also use the setup scripts for a local install under `/usr/local`.

The `scripts/` folder has three helper scripts:

- `./scripts/setup-cyri-session.sh [--dark|--light] [--theme NAME] [--binary PATH] [--skip-build] [--skip-packages]` installs cyri, session files, portals, themes, and systemd or dinit units for the first time.
- `./scripts/update-cyri.sh [--binary PATH] [--skip-build]` rebuilds and installs updated cyri files without touching packages, themes, or GTK settings.
- `./scripts/uninstall-cyri.sh [--keep-config] [--dry-run]` removes cyri from user files and system paths. `--keep-config` keeps `~/.config/cyri` and `~/.local/share/cyri`.

Run the scripts as your normal user, not as root. They ask for sudo when needed.
Log out and back in after running a script.

After installing, start cyri from your display manager like GDM.
Press <kbd>Super</kbd><kbd>T</kbd> to run a terminal ([Alacritty]) and <kbd>Super</kbd><kbd>D</kbd> to run an application launcher ([fuzzel]).
To exit cyri, press <kbd>Super</kbd><kbd>Shift</kbd><kbd>E</kbd>.

If you're not using a display manager, you should run `cyri-session` (systemd/dinit) or `cyri --session` (others) from a TTY.
The `--session` flag will make cyri import its environment variables globally into the system manager and D-Bus, and start its D-Bus services.
The `cyri-session` script will additionally start cyri as a systemd/dinit service, which starts up a graphical session target required by some services like portals.

> [!WARNING]
> Running cyri directly from a TTY means that exiting or crashing cyri will put the user straight into an unlocked shell prompt.
> Set up a display manager to avoid this.

You can also run `cyri` inside an existing desktop session.
Then it will open as a window, where you can give it a try.
Note that this windowed mode is mainly meant for development, so it is a bit buggy (in particular, there are issues with hotkeys).

Next, see the [list of important software](./Important-Software.md) required for normal desktop use, like a notification daemon and portals.
Also, check the [configuration introduction](./Configuration:-Introduction.md) page to get started configuring cyri.
There you can find links to other pages containing thorough documentation and examples for all options.
Finally, the [Xwayland](./Xwayland.md) page explains how to run X11 applications on cyri.

### Desktop environments

Cyri is a compositor, not a full desktop environment, so you need a shell or panel for a complete desktop.
Some desktop shells that work with cyri are:

- [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell)
- [Noctalia](https://github.com/noctalia-dev/noctalia-shell)

You can also use other Wayland panels, bars, notification daemons, and launchers that support layer-shell.

### Default applications

If you install cyri alongside GNOME or KDE and want to keep their default app associations (e.g. which image viewer or video player to use), symlink their `mimeapps.list` like so:

```
ln -s /usr/share/applications/gnome-mimeapps.list ~/.local/share/applications/cyri-mimeapps.list
```

### NVIDIA

The NVIDIA drivers currently have an issue with high VRAM usage due to a heap reuse quirk.
You're recommended to apply a manual fix documented [here](./Nvidia.md) if you run cyri on an NVIDIA GPU.

NVIDIA GPUs can have problems running cyri (for example, the screen remains black upon starting from a TTY).
Sometimes, the problems can be fixed.
You can try the following:

1. Update NVIDIA drivers. You need a GPU and drivers recent enough to support GBM.
2. Make sure kernel modesetting is enabled. This usually involves adding `nvidia-drm.modeset=1` to the kernel command line. Find and follow a guide for your distribution. Guides from other Wayland compositors can help.

### Asahi, ARM, and other kmsro devices

On some of these systems, cyri fails to correctly detect the primary render device.
If you're getting a black screen when starting cyri on a TTY, you can try to set the device manually.

First, find which devices you have:

```
$ ls -l /dev/dri/
drwxr-xr-x@       - root 14 мая 07:07 by-path
crw-rw----@   226,0 root 14 мая 07:07 card0
crw-rw----@   226,1 root 14 мая 07:07 card1
crw-rw-rw-@ 226,128 root 14 мая 07:07 renderD128
crw-rw-rw-@ 226,129 root 14 мая 07:07 renderD129
```

You will likely have one `render` device and two `card` devices.

Open the cyri config file at `/var/lib/cynager/niri/config.kdl` (or `/tmp/cyri.kdl` when the first file is missing) and put your `render` device path like this:

```kdl
debug {
    render-drm-device "/dev/dri/renderD128"
}
```

Save, then try to start cyri again.
If you still get a black screen, try using each of the `card` devices.

### Nix/NixOS

There's a common problem of mesa drivers going out of sync with cyri, so make sure your system mesa version matches the cyri mesa version.
When this happens, you usually see a black screen when trying to start cyri from a TTY.

Also, on Intel graphics, you may need a workaround described [here](https://wiki.nixos.org/wiki/Intel_Graphics).

### Virtual Machines

To run cyri in a VM, make sure to enable 3D acceleration.

## Main Default Hotkeys

When running on a TTY, the Mod key is <kbd>Super</kbd>.
When running in a window, the Mod key is <kbd>Alt</kbd>.

The general system is: if a hotkey switches somewhere, then adding <kbd>Ctrl</kbd> will move the focused window or column there.

| Hotkey | Description |
| ------ | ----------- |
| <kbd>Mod</kbd><kbd>Shift</kbd><kbd>/</kbd> | Show a list of important cyri hotkeys |
| <kbd>Mod</kbd><kbd>T</kbd> | Spawn `alacritty` (terminal) |
| <kbd>Mod</kbd><kbd>D</kbd> | Spawn `fuzzel` (application launcher) |
| <kbd>Super</kbd><kbd>Alt</kbd><kbd>L</kbd> | Spawn `swaylock` (screen locker) |
| <kbd>Mod</kbd><kbd>Q</kbd> | Close the focused window |
| <kbd>Mod</kbd><kbd>H</kbd> or <kbd>Mod</kbd><kbd>←</kbd> | Focus the column to the left |
| <kbd>Mod</kbd><kbd>L</kbd> or <kbd>Mod</kbd><kbd>→</kbd> | Focus the column to the right |
| <kbd>Mod</kbd><kbd>J</kbd> or <kbd>Mod</kbd><kbd>↓</kbd> | Focus the window below in a column |
| <kbd>Mod</kbd><kbd>K</kbd> or <kbd>Mod</kbd><kbd>↑</kbd> | Focus the window above in a column |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>H</kbd> or <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>←</kbd> | Move the focused column to the left |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>L</kbd> or <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>→</kbd> | Move the focused column to the right |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>J</kbd> or <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>↓</kbd> | Move the focused window below in a column |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>K</kbd> or <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>↑</kbd> | Move the focused window above in a column |
| <kbd>Mod</kbd><kbd>Shift</kbd><kbd>H</kbd><kbd>J</kbd><kbd>K</kbd><kbd>L</kbd> or <kbd>Mod</kbd><kbd>Shift</kbd><kbd>←</kbd><kbd>↓</kbd><kbd>↑</kbd><kbd>→</kbd> | Focus the monitor to the side |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>Shift</kbd><kbd>H</kbd><kbd>J</kbd><kbd>K</kbd><kbd>L</kbd> or <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>Shift</kbd><kbd>←</kbd><kbd>↓</kbd><kbd>↑</kbd><kbd>→</kbd> | Move the focused column to the monitor to the side |
| <kbd>Mod</kbd><kbd>U</kbd> or <kbd>Mod</kbd><kbd>PageDown</kbd> | Switch to workspace 2 (tiled workspace) |
| <kbd>Mod</kbd><kbd>I</kbd> or <kbd>Mod</kbd><kbd>PageUp</kbd> | Switch to workspace 1 (floating workspace) |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>U</kbd> or <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>PageDown</kbd> | Move the focused column to workspace 2 |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>I</kbd> or <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>PageUp</kbd> | Move the focused column to workspace 1 |
| <kbd>Mod</kbd><kbd>[</kbd> | Consume or expel the focused window to the left |
| <kbd>Mod</kbd><kbd>]</kbd> | Consume or expel the focused window to the right |
| <kbd>Mod</kbd><kbd>R</kbd> and <kbd>Mod</kbd><kbd>Shift</kbd><kbd>R</kbd> | Toggle between preset column widths forward and back |
| <kbd>Mod</kbd><kbd>F</kbd> | Maximize column |
| <kbd>Mod</kbd><kbd>M</kbd> | Maximize window to screen edges |
| <kbd>Mod</kbd><kbd>W</kbd> | Toggle tabbed display for the focused column |
| <kbd>Mod</kbd><kbd>C</kbd> | Center column within view |
| <kbd>Mod</kbd><kbd>-</kbd> | Decrease column width by 10% |
| <kbd>Mod</kbd><kbd>=</kbd> | Increase column width by 10% |
| <kbd>Mod</kbd><kbd>Shift</kbd><kbd>-</kbd> | Decrease window height by 10% |
| <kbd>Mod</kbd><kbd>Shift</kbd><kbd>=</kbd> | Increase window height by 10% |
| <kbd>Mod</kbd><kbd>Ctrl</kbd><kbd>R</kbd> | Reset window height back to automatic |
| <kbd>Mod</kbd><kbd>Shift</kbd><kbd>F</kbd> | Toggle full-screen on the focused window |
| <kbd>Mod</kbd><kbd>V</kbd> | Move the focused window between the floating and the tiling layout |
| <kbd>Mod</kbd><kbd>Shift</kbd><kbd>V</kbd> | Switch focus between the floating and the tiling layout |
| <kbd>PrtSc</kbd> | Take an area screenshot. Select the area to screenshot with mouse, then press Space to save the screenshot, or Escape to cancel |
| <kbd>Alt</kbd><kbd>PrtSc</kbd> | Take a screenshot of the focused window to clipboard and to `~/Pictures/Screenshots/` |
| <kbd>Ctrl</kbd><kbd>PrtSc</kbd> | Take a screenshot of the focused monitor to clipboard and to `~/Pictures/Screenshots/` |
| <kbd>Mod</kbd><kbd>Shift</kbd><kbd>E</kbd> or <kbd>Ctrl</kbd><kbd>Alt</kbd><kbd>Delete</kbd> | Exit cyri |

## Building

First, install the dependencies for your distribution.

- Ubuntu 24.04:

    ```sh
    sudo apt-get install -y gcc clang libudev-dev libgbm-dev libxkbcommon-dev libegl1-mesa-dev libwayland-dev libinput-dev libdbus-1-dev libsystemd-dev libseat-dev libpipewire-0.3-dev libpango1.0-dev libdisplay-info-dev
    ```

- Fedora:

    ```sh
    sudo dnf install gcc libudev-devel libgbm-devel libxkbcommon-devel wayland-devel libinput-devel dbus-devel systemd-devel libseat-devel pipewire-devel pango-devel cairo-gobject-devel clang libdisplay-info-devel
    ```

Next, get latest stable Rust: https://rustup.rs/

Then, build cyri with `cargo build --release`.

Check Cargo.toml for a list of build features.
For example, you can replace systemd integration with dinit integration using `cargo build --release --no-default-features --features dinit,dbus,xdp-gnome-screencast`.

> [!WARNING]
> Do NOT build with `--all-features`!
>
> Some features are meant only for development use.
> For example, one of the features enables collection of profiling data into a memory buffer that will grow indefinitely until you run out of memory.

### NixOS/Nix

The repository includes a Nix flake that provides a devshell with the required dependencies. Use `nix build` to build cyri, and then run `./result/bin/cyri`.

If you're not on NixOS, you may need [NixGL](https://github.com/nix-community/nixGL) to run the resulting binary:

```sh
nix run --impure github:guibou/nixGL -- ./result/bin/cyri
```

### Manual Installation

If installing directly without a package, the recommended file destinations are slightly different.
In this case, put the files in the directories indicated in the table below.
These may vary depending on your distribution.

The service starts `cyri` from `PATH`. Installing cyri in `/usr/local/bin` works with the default service file; if you install it elsewhere, update `ExecStart` in `cyri.service`.

| File | Destination |
| ---- | ----------- |
| `target/release/cyri` | `/usr/local/bin/` |
| `resources/cyri-session` | `/usr/local/bin/` |
| `resources/cyri.desktop`  | `/usr/local/share/wayland-sessions/` |
| `resources/cyri-portals.conf` | `/usr/local/share/xdg-desktop-portal/` |
| `resources/cyri.service` (systemd) | `/usr/local/lib/systemd/user/` |
| `resources/cyri-shutdown.target` (systemd) | `/usr/local/lib/systemd/user/` |
| `resources/dinit/cyri` (dinit) | `/usr/local/lib/dinit.d/user/` |
| `resources/dinit/cyri.target` (dinit) | `/usr/local/lib/dinit.d/user/` |
| `resources/rs.bxt.cyri.desktop` | `/usr/local/share/applications/` |
| `resources/cyri.png` | `/usr/local/share/icons/hicolor/256x256/apps/` |
| `resources/cyri.svg` | `/usr/local/share/icons/hicolor/scalable/apps/` |

The `scripts/setup-cyri-session.sh` script installs these files for you.

[Alacritty]: https://github.com/alacritty/alacritty
[fuzzel]: https://codeberg.org/dnkl/fuzzel
