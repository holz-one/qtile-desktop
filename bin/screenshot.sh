#!/usr/bin/env bash
# Universal Screenshot Tool
# Supports: Flameshot, Maim, Scrot, XFCE4 Screenshooter, GNOME Screenshot
# Usage: screenshot.sh [full|select]

MODE="${1:-full}"
PICTURES_DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$PICTURES_DIR" 2>/dev/null || PICTURES_DIR="$HOME"
TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
FILENAME="${PICTURES_DIR}/screenshot_${TIMESTAMP}.png"

if command -v flameshot &>/dev/null; then
    if [ "$MODE" = "select" ]; then
        flameshot gui
    else
        flameshot full -p "$PICTURES_DIR"
    fi
    exit 0
fi

if command -v maim &>/dev/null; then
    if [ "$MODE" = "select" ]; then
        maim -s "$FILENAME"
    else
        maim "$FILENAME"
    fi
    if command -v xclip &>/dev/null; then
        xclip -selection clipboard -t image/png "$FILENAME" 2>/dev/null || true
    fi
    notify-send "Screenshot Captured" "$FILENAME" -i camera-photo 2>/dev/null || true
    exit 0
fi

if command -v scrot &>/dev/null; then
    if [ "$MODE" = "select" ]; then
        scrot -s "$FILENAME"
    else
        scrot "$FILENAME"
    fi
    notify-send "Screenshot Captured" "$FILENAME" -i camera-photo 2>/dev/null || true
    exit 0
fi

if command -v xfce4-screenshooter &>/dev/null; then
    if [ "$MODE" = "select" ]; then
        xfce4-screenshooter -r
    else
        xfce4-screenshooter -f
    fi
    exit 0
fi

if command -v gnome-screenshot &>/dev/null; then
    if [ "$MODE" = "select" ]; then
        gnome-screenshot -a
    else
        gnome-screenshot
    fi
    exit 0
fi

notify-send "Screenshot" "No screenshot tool found. Install flameshot, scrot, or maim." 2>/dev/null || true
exit 1
