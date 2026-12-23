#!/usr/bin/env bash
# Rebuild cyri and install the files in /usr/local.
#
# Usage:
#   ./scripts/update-cyri.sh [--binary PATH] [--skip-build]
#
# This is for updates after code changes. It installs the binary, session
# files, desktop entry, icons, portals.conf and systemd/dinit units into
# /usr/local. It does not install packages, themes or GTK settings.
# Run it as your normal user, not as root.
# Log out and back in (or restart cyri) after the script finishes.

set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)
RES="$REPO_DIR/resources"

BINARY=""
SKIP_BUILD=0

usage() {
    sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
}

log() { printf '\n[update] %s\n' "$*"; }

while [ $# -gt 0 ]; do
    case "$1" in
        --binary)
            shift
            [ $# -gt 0 ] || { echo "--binary needs a path" >&2; exit 2; }
            BINARY="$1"
            ;;
        --skip-build) SKIP_BUILD=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this script as your normal user, not as root." >&2
    exit 1
fi

have() { command -v "$1" >/dev/null 2>&1; }

for f in cyri-session cyri.desktop cyri-portals.conf cyri.service \
         cyri-shutdown.target rs.bxt.cyri.desktop cyri.png cyri.svg; do
    if [ ! -f "$RES/$f" ]; then
        echo "Missing file: $RES/$f" >&2
        exit 1
    fi
done

if [ -n "$BINARY" ]; then
    if [ ! -x "$BINARY" ]; then
        echo "Binary is missing or not executable: $BINARY" >&2
        exit 1
    fi
elif [ "$SKIP_BUILD" -eq 1 ]; then
    BINARY="$REPO_DIR/target/release/cyri"
    if [ ! -x "$BINARY" ]; then
        echo "--skip-build was given, but target/release/cyri does not exist." >&2
        exit 1
    fi
else
    log "Building cyri (cargo build --release)"
    (cd "$REPO_DIR" && cargo build --release)
    BINARY="$REPO_DIR/target/release/cyri"
fi

if have sudo; then
    SUDO="sudo"
    sudo -v
else
    echo "This script needs sudo to install files in /usr/local." >&2
    exit 1
fi

log "Installing cyri files to /usr/local"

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

# dinit units, only when dinit is present.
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

if have systemctl && systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user daemon-reload || true
fi

cat <<EOF

Done. Restart cyri to use the new binary:
  - Log out of your session and log back in, or
  - Restart cyri from your display manager.
EOF
