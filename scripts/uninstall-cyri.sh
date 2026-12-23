#!/usr/bin/env bash
# Remove cyri user-level and system-wide files.
#
# Usage:
#   ./scripts/uninstall-cyri.sh [--keep-config] [--dry-run] [--help]
#
# This removes files from:
#   /usr/local/...      (current install paths)
#   /usr/share/..., /etc/systemd/user/..., /etc/dinit.d/user/... (old paths)
#   ~/.local/..., ~/.config/..., ~/.cache/... (user-level files)
#
# It removes the user config (~/.config/cyri) and data (~/.local/share/cyri)
# unless --keep-config is given. Run it as your normal user, not as root.
# It asks for sudo when needed. Log out and back in after it finishes.

set -euo pipefail

KEEP_CONFIG=0
DRY_RUN=0

usage() {
    sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
}

log() { printf '\n[uninstall] %s\n' "$*"; }

while [ $# -gt 0 ]; do
    case "$1" in
        --keep-config) KEEP_CONFIG=1 ;;
        --dry-run) DRY_RUN=1 ;;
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

remove() {
    local path="$1"
    if [ -e "$path" ] || [ -L "$path" ]; then
        if [ "$DRY_RUN" -eq 1 ]; then
            echo "  would remove $path"
        else
            $SUDO rm -rf -- "$path"
            echo "  removed $path"
        fi
    fi
}

if have sudo; then
    SUDO="sudo"
    if [ "$DRY_RUN" -eq 0 ]; then
        sudo -v
    fi
else
    SUDO=""
fi

if have pgrep && pgrep -x cyri >/dev/null 2>&1; then
    echo "WARNING: cyri is running. Log out of cyri first." >&2
fi

log "Removing user-level files"
# Binaries installed in the user home, if any.
remove "$HOME/.local/bin/cyri"
remove "$HOME/.local/bin/cyri-session"
# Desktop entries and session files.
remove "$HOME/.local/share/wayland-sessions/cyri.desktop"
remove "$HOME/.local/share/xdg-desktop-portal/cyri-portals.conf"
remove "$HOME/.local/share/applications/rs.bxt.cyri.desktop"
remove "$HOME/.local/share/icons/hicolor/256x256/apps/cyri.png"
remove "$HOME/.local/share/icons/hicolor/scalable/apps/cyri.svg"
# User systemd units.
remove "$HOME/.config/systemd/user/cyri.service"
remove "$HOME/.config/systemd/user/cyri-shutdown.target"
remove "$HOME/.config/systemd/user/graphical-session.target.wants/cyri.service"
# User dinit units.
remove "$HOME/.config/dinit.d/cyri"
remove "$HOME/.config/dinit.d/cyri.target"
remove "$HOME/.config/dinit.d/cyri.d"
# Cache.
remove "$HOME/.cache/cyri"

if [ "$KEEP_CONFIG" -eq 1 ]; then
    log "Keeping config and data (--keep-config)"
else
    log "Removing config and data"
    remove "$HOME/.config/cyri"
    remove "$HOME/.local/share/cyri"
fi

log "Removing system-wide files"
if [ -z "$SUDO" ]; then
    echo "  sudo is not installed. Skip system-wide files." >&2
else
    # /usr/local (current install paths).
    remove /usr/local/bin/cyri
    remove /usr/local/bin/cyri-session
    remove /usr/local/share/wayland-sessions/cyri.desktop
    remove /usr/local/share/xdg-desktop-portal/cyri-portals.conf
    remove /usr/local/lib/systemd/user/cyri.service
    remove /usr/local/lib/systemd/user/cyri-shutdown.target
    remove /usr/local/lib/systemd/user/graphical-session.target.wants/cyri.service
    remove /usr/local/share/applications/rs.bxt.cyri.desktop
    remove /usr/local/share/icons/hicolor/256x256/apps/cyri.png
    remove /usr/local/share/icons/hicolor/scalable/apps/cyri.svg
    remove /usr/local/lib/dinit.d/user/cyri
    remove /usr/local/lib/dinit.d/user/cyri.target
    remove /usr/local/lib/dinit.d/user/cyri.d
    # Old paths.
    remove /usr/share/xdg-desktop-portal/cyri-portals.conf
    remove /etc/systemd/user/cyri.service
    remove /etc/systemd/user/cyri-shutdown.target
    remove /etc/systemd/user/graphical-session.target.wants/cyri.service
    remove /etc/dinit.d/user/cyri
    remove /etc/dinit.d/user/cyri.target
    remove /etc/dinit.d/user/cyri.d
    # System-wide config, if present.
    remove /etc/cyri/config.kdl
    # Clean empty directories we may have created.
    if [ "$DRY_RUN" -eq 0 ]; then
        $SUDO rmdir /etc/cyri 2>/dev/null || true
        $SUDO rmdir /usr/local/lib/dinit.d/user 2>/dev/null || true
        $SUDO rmdir /usr/local/lib/dinit.d 2>/dev/null || true
    fi

    if [ "$DRY_RUN" -eq 0 ]; then
        if have update-desktop-database; then
            $SUDO update-desktop-database /usr/local/share/applications >/dev/null 2>&1 || true
        fi
        if have gtk-update-icon-cache; then
            $SUDO gtk-update-icon-cache -qtf /usr/local/share/icons/hicolor >/dev/null 2>&1 || true
        fi
    fi
fi

if [ "$DRY_RUN" -eq 0 ] && have systemctl && systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user daemon-reload || true
fi

if [ "$DRY_RUN" -eq 0 ]; then
    log "Checking remaining files"
    for f in /usr/local/bin/cyri /usr/local/bin/cyri-session \
             /usr/local/share/wayland-sessions/cyri.desktop \
             /usr/local/share/xdg-desktop-portal/cyri-portals.conf \
             /usr/share/xdg-desktop-portal/cyri-portals.conf \
             /usr/local/lib/systemd/user/cyri.service \
             /etc/systemd/user/cyri.service \
             "$HOME/.config/cyri" "$HOME/.local/share/cyri"; do
        if [ -e "$f" ]; then
            echo "  still exists: $f"
        fi
    done
fi

cat <<EOF

Done. Log out of your session to finish. You can then remove this repo folder.
EOF
