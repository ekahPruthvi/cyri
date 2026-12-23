#!/usr/bin/env bash
# Install cyri and set up portals, GTK themes and dark/light mode.
#
# Usage:
#   ./scripts/setup-cyri-session.sh [--dark|--light] [--theme NAME]
#                                   [--binary PATH] [--skip-build]
#                                   [--skip-packages] [--help]
#
# This script installs:
#   cyri                  -> /usr/local/bin/cyri
#   cyri-session          -> /usr/local/bin/cyri-session
#   cyri.desktop          -> /usr/local/share/wayland-sessions/cyri.desktop
#   cyri-portals.conf     -> /usr/local/share/xdg-desktop-portal/cyri-portals.conf
#   cyri.service          -> /usr/local/lib/systemd/user/cyri.service
#   cyri-shutdown.target  -> /usr/local/lib/systemd/user/cyri-shutdown.target
#   rs.bxt.cyri.desktop   -> /usr/local/share/applications/rs.bxt.cyri.desktop
#   cyri.png              -> /usr/local/share/icons/hicolor/256x256/apps/cyri.png
#   cyri.svg              -> /usr/local/share/icons/hicolor/scalable/apps/cyri.svg
#   dinit units           -> /usr/local/lib/dinit.d/user/ (only when dinit is present)
#
# It also installs the portal packages, sets the GSettings color scheme and
# GTK theme, and writes ~/.config/gtk-3.0/settings.ini and gtk-4.0/settings.ini.
# Run it as your normal user, not as root. It asks for sudo when needed.

set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)
RES="$REPO_DIR/resources"

MODE="dark"
THEME="adw-gtk3-dark"
BINARY=""
SKIP_BUILD=0
SKIP_PACKAGES=0
SUDO=""

usage() {
    sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'
}

log() { printf '\n[setup] %s\n' "$*"; }
warn() { printf '[setup] WARNING: %s\n' "$*" >&2; }

while [ $# -gt 0 ]; do
    case "$1" in
        --dark) MODE="dark" ;;
        --light) MODE="light" ;;
        --theme)
            shift
            [ $# -gt 0 ] || { echo "--theme needs a value" >&2; exit 2; }
            THEME="$1"
            ;;
        --binary)
            shift
            [ $# -gt 0 ] || { echo "--binary needs a path" >&2; exit 2; }
            BINARY="$1"
            ;;
        --skip-build) SKIP_BUILD=1 ;;
        --skip-packages) SKIP_PACKAGES=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this script as your normal user, not as root." >&2
    exit 1
fi

if [ "$MODE" = "dark" ]; then
    COLOR_SCHEME="prefer-dark"
    GTK_THEME="${THEME:-Adwaita-dark}"
    PREFER_DARK="1"
else
    COLOR_SCHEME="default"
    GTK_THEME="${THEME:-Adwaita}"
    PREFER_DARK="0"
fi

have() { command -v "$1" >/dev/null 2>&1; }

for f in cyri-session cyri.desktop cyri-portals.conf cyri.service \
         cyri-shutdown.target rs.bxt.cyri.desktop cyri.png cyri.svg; do
    if [ ! -f "$RES/$f" ]; then
        echo "Missing file: $RES/$f" >&2
        exit 1
    fi
done

need_root() {
    if have sudo; then
        SUDO="sudo"
        sudo -v
    else
        echo "This script needs sudo to install system files." >&2
        exit 1
    fi
}

install_packages() {
    log "Installing portal packages"
    local pkgs=() cmd=()
    if have apt-get; then
        pkgs=(xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-gnome dconf-cli libglib2.0-bin)
        cmd=(apt-get install -y)
    elif have dnf; then
        pkgs=(xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-gnome dconf glib2)
        cmd=(dnf install -y)
    elif have pacman; then
        pkgs=(xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-gnome dconf)
        cmd=(pacman -S --needed --noconfirm)
    elif have zypper; then
        pkgs=(xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-gnome dconf glib2-tools)
        cmd=(zypper -n install)
    else
        warn "No known package manager found. Install these packages yourself:"
        warn "xdg-desktop-portal, xdg-desktop-portal-gtk, xdg-desktop-portal-gnome, dconf, gsettings (glib2)"
        return
    fi
    need_root
    $SUDO "${cmd[@]}" "${pkgs[@]}"
}

build_cyri() {
    log "Preparing the cyri binary"

    if [ -n "$BINARY" ]; then
        if [ ! -x "$BINARY" ]; then
            echo "Binary is missing or not executable: $BINARY" >&2
            exit 1
        fi
        echo "  using $BINARY"
        return
    fi

    if [ "$SKIP_BUILD" -eq 1 ]; then
        if [ ! -x "$REPO_DIR/target/release/cyri" ]; then
            echo "--skip-build was given, but target/release/cyri does not exist." >&2
            exit 1
        fi
        BINARY="$REPO_DIR/target/release/cyri"
        echo "  using $BINARY"
        return
    fi

    if [ -x "$REPO_DIR/target/release/cyri" ] && \
       [ -z "$(find "$REPO_DIR/src" "$REPO_DIR/cyri-config/src" "$REPO_DIR/cyri-ipc/src" \
                "$REPO_DIR/Cargo.toml" -newer "$REPO_DIR/target/release/cyri" 2>/dev/null | head -n 1)" ]; then
        BINARY="$REPO_DIR/target/release/cyri"
        echo "  release binary is up to date: $BINARY"
        return
    fi

    if ! have cargo; then
        echo "cargo is not installed. Install Rust from https://rustup.rs, or pass --binary PATH." >&2
        exit 1
    fi

    echo "  building cyri (cargo build --release)"
    (cd "$REPO_DIR" && cargo build --release)
    BINARY="$REPO_DIR/target/release/cyri"
}

install_system_files() {
    log "Installing cyri and session files"
    need_root

    # Binary and session launcher.
    $SUDO install -Dm 755 "$BINARY" /usr/local/bin/cyri
    $SUDO install -Dm 755 "$RES/cyri-session" /usr/local/bin/cyri-session
    echo "  /usr/local/bin/cyri"
    echo "  /usr/local/bin/cyri-session"

    # Display manager entry.
    $SUDO install -Dm 644 "$RES/cyri.desktop" /usr/local/share/wayland-sessions/cyri.desktop
    echo "  /usr/local/share/wayland-sessions/cyri.desktop"

    # Portal configuration.
    $SUDO install -Dm 644 "$RES/cyri-portals.conf" /usr/local/share/xdg-desktop-portal/cyri-portals.conf
    echo "  /usr/local/share/xdg-desktop-portal/cyri-portals.conf"

    # systemd user units.
    $SUDO install -Dm 644 "$RES/cyri.service" /usr/local/lib/systemd/user/cyri.service
    $SUDO install -Dm 644 "$RES/cyri-shutdown.target" /usr/local/lib/systemd/user/cyri-shutdown.target
    echo "  /usr/local/lib/systemd/user/cyri.service"
    echo "  /usr/local/lib/systemd/user/cyri-shutdown.target"

    # Application entry and icons.
    $SUDO install -Dm 644 "$RES/rs.bxt.cyri.desktop" /usr/local/share/applications/rs.bxt.cyri.desktop
    $SUDO install -Dm 644 "$RES/cyri.png" /usr/local/share/icons/hicolor/256x256/apps/cyri.png
    $SUDO install -Dm 644 "$RES/cyri.svg" /usr/local/share/icons/hicolor/scalable/apps/cyri.svg
    echo "  /usr/local/share/applications/rs.bxt.cyri.desktop"
    echo "  /usr/local/share/icons/hicolor/{256x256,scalable}/apps/cyri.{png,svg}"

    # dinit units, only when dinit is used.
    if have dinitctl || [ -d /etc/dinit.d/user ] || [ -d /usr/local/lib/dinit.d/user ]; then
        $SUDO install -Dm 644 "$RES/dinit/cyri" /usr/local/lib/dinit.d/user/cyri
        $SUDO install -Dm 644 "$RES/dinit/cyri.target" /usr/local/lib/dinit.d/user/cyri.target
        echo "  /usr/local/lib/dinit.d/user/cyri"
        echo "  /usr/local/lib/dinit.d/user/cyri.target"
    fi

    if have update-desktop-database; then
        $SUDO update-desktop-database /usr/local/share/applications >/dev/null 2>&1 || true
    fi
    if have gtk-update-icon-cache; then
        $SUDO gtk-update-icon-cache -qtf /usr/local/share/icons/hicolor >/dev/null 2>&1 || true
    fi
}

reload_systemd_user() {
    log "Reloading systemd user units"
    if have systemctl && systemctl --user show-environment >/dev/null 2>&1; then
        systemctl --user daemon-reload || true
        echo "  user manager reloaded"
    else
        echo "  No systemd user session here. The units load at next login."
    fi
}

# Run a command with a D-Bus session if the script runs from a TTY.
with_session_bus() {
    if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
        "$@"
    elif have dbus-run-session; then
        dbus-run-session -- "$@"
    else
        "$@"
    fi
}

set_gsettings() {
    log "Setting GSettings (mode: $MODE, theme: $GTK_THEME)"
    if ! have gsettings; then
        warn "gsettings is not installed. Skip this step."
        return
    fi

    if ! with_session_bus gsettings set org.gnome.desktop.interface color-scheme "'$COLOR_SCHEME'"; then
        warn "Could not set color-scheme. Check that gsettings-desktop-schemas and dconf are installed."
    fi
    if ! with_session_bus gsettings set org.gnome.desktop.interface gtk-theme "'$GTK_THEME'"; then
        warn "Could not set gtk-theme."
    fi
    echo "  color-scheme=$COLOR_SCHEME gtk-theme=$GTK_THEME"
}

# Add or replace keys under [Settings] in a GTK settings.ini file.
upsert_gtk_settings() {
    local file="$1"
    mkdir -p "$(dirname -- "$file")"
    [ -f "$file" ] || printf '[Settings]\n' > "$file"

    if ! grep -q '^\[Settings\]' "$file"; then
        printf '\n[Settings]\n' >> "$file"
    fi

    set_ini() {
        local key="$1" value="$2"
        if grep -q "^[[:space:]]*$key[[:space:]]*=" "$file"; then
            sed -i -E "s|^[[:space:]]*$key[[:space:]]*=.*|$key=$value|" "$file"
        else
            awk -v k="$key=$value" '
                { print }
                /^\[Settings\]/ && !done { print k; done=1 }
            ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
        fi
    }

    set_ini "gtk-theme-name" "$GTK_THEME"
    set_ini "gtk-application-prefer-dark-theme" "$PREFER_DARK"
    echo "  $file"
}

write_gtk_configs() {
    log "Writing GTK settings.ini"
    upsert_gtk_settings "$HOME/.config/gtk-3.0/settings.ini"
    upsert_gtk_settings "$HOME/.config/gtk-4.0/settings.ini"
}

restart_portals() {
    log "Restarting xdg-desktop-portal"
    if ! have systemctl || ! systemctl --user show-environment >/dev/null 2>&1; then
        echo "  No systemd user session here. Restart your session to load the portals."
        return
    fi
    systemctl --user restart xdg-desktop-portal.service 2>/dev/null || true
    systemctl --user restart xdg-desktop-portal-gtk.service 2>/dev/null || true
    systemctl --user restart xdg-desktop-portal-gnome.service 2>/dev/null || true
}

check_result() {
    log "Checking the setup"
    echo "  binary: $(command -v cyri || echo MISSING)"
    echo "  session launcher: $(command -v cyri-session || echo MISSING)"
    echo "  portals.conf: $( [ -f /usr/local/share/xdg-desktop-portal/cyri-portals.conf ] && echo OK || echo MISSING )"

    if have gsettings; then
        printf '  color-scheme: '
        with_session_bus gsettings get org.gnome.desktop.interface color-scheme || true
        printf '  gtk-theme:    '
        with_session_bus gsettings get org.gnome.desktop.interface gtk-theme || true
    fi

    if [ -n "${XDG_CURRENT_DESKTOP:-}" ]; then
        echo "  XDG_CURRENT_DESKTOP=$XDG_CURRENT_DESKTOP"
    else
        warn "XDG_CURRENT_DESKTOP is not set in this shell. Start cyri with cyri-session."
    fi

    if have systemctl && systemctl --user show-environment >/dev/null 2>&1; then
        echo "  portal units:"
        systemctl --user list-units --type=service --all --no-legend 'xdg-desktop-portal*' 2>/dev/null \
            | awk '{printf "    %s %s %s\n", $1, $3, $4}' || true
    fi
}

if [ "$SKIP_PACKAGES" -eq 0 ]; then
    install_packages
else
    log "Skipping package installation"
fi

build_cyri
install_system_files
reload_systemd_user
set_gsettings
write_gtk_configs
restart_portals
check_result

cat <<EOF

Done. Next steps:
  1. Log out of your current session.
  2. Start cyri through a display manager (choose Cyri), or run cyri-session on a TTY.
  3. Run "systemctl --user list-units 'xdg-desktop-portal*'" and check that the portals are running.
  4. Test dark/light switching from a terminal inside the cyri session:
       gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
       gsettings set org.gnome.desktop.interface color-scheme 'default'
     GTK3 apps may need a restart. GTK4/libadwaita apps change live.
EOF
