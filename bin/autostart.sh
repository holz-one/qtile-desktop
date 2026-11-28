#!/usr/bin/env bash
# Qtile Autostart Script
# Runs once upon Qtile session startup.

export PATH="$HOME/.local/bin:$PATH"

# Network & Bluetooth Applets (avoid duplicate instances)
if command -v nm-applet &>/dev/null; then
    pgrep -x nm-applet >/dev/null || nm-applet &
fi

if command -v blueman-applet &>/dev/null; then
    pgrep -x blueman-applet >/dev/null || blueman-applet &
fi

# Notification Daemon
if command -v dunst &>/dev/null; then
    pgrep -x dunst >/dev/null || dunst &
fi

# Compositor (Picom) for smooth transparency and tear-free rendering
if command -v picom &>/dev/null; then
    pgrep -x picom >/dev/null || picom -b &
fi

# PipeWire / WirePlumber audio services (if running under systemd user session)
if systemctl --user is-system-running &>/dev/null || [ -n "${XDG_RUNTIME_DIR:-}" ]; then
    systemctl --user restart pipewire pipewire-pulse wireplumber 2>/dev/null || true
fi

# Set Wallpaper
WP_DIR="$HOME/.config/qtile/wp"
BG_IMG=""
if [ -f "$WP_DIR/bg.jpeg" ]; then
    BG_IMG="$WP_DIR/bg.jpeg"
elif [ -f "$WP_DIR/bg.png" ]; then
    BG_IMG="$WP_DIR/bg.png"
fi

if [ -n "$BG_IMG" ]; then
    if command -v feh &>/dev/null; then
        feh --bg-fill "$BG_IMG" &
    elif command -v xwallpaper &>/dev/null; then
        xwallpaper --zoom "$BG_IMG" &
    fi
fi
