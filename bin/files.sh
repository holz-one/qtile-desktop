#!/usr/bin/env bash
# Universal File Manager Launcher
# Supports: Lubuntu (pcmanfm-qt), DietPi/Raspberry Pi (pcmanfm), Xubuntu (thunar),
# Ubuntu (nautilus), Cinnamon (nemo), MATE (caja), KDE (dolphin), and terminal/rofi fallbacks.

TARGET_DIR="${1:-$HOME}"

# GUI File Managers in order of preference
GUI_FILE_MANAGERS=(
    "pcmanfm-qt"
    "pcmanfm"
    "thunar"
    "nautilus"
    "nemo"
    "caja"
    "dolphin"
    "spacefm"
    "doublecmd"
)

for fm in "${GUI_FILE_MANAGERS[@]}"; do
    if command -v "$fm" &>/dev/null; then
        nohup "$fm" "$TARGET_DIR" >/dev/null 2>&1 &
        exit 0
    fi
done

# Try XDG default file manager
if command -v xdg-open &>/dev/null; then
    nohup xdg-open "$TARGET_DIR" >/dev/null 2>&1 &
    exit 0
fi

# Fallback to Rofi filebrowser if installed
if command -v rofi &>/dev/null; then
    THEME_FLAG=""
    if [ -f "$HOME/.config/qtile/apps.rasi" ]; then
        THEME_FLAG="-theme $HOME/.config/qtile/apps.rasi"
    fi
    exec rofi -show filebrowser $THEME_FLAG
fi

# Terminal File Manager Fallback in available terminal emulator
TERM_EMU="${TERMINAL:-kitty}"
if ! command -v "$TERM_EMU" &>/dev/null; then
    for t in alacritty qterminal xfce4-terminal lxterminal xterm; do
        if command -v "$t" &>/dev/null; then
            TERM_EMU="$t"
            break
        fi
    done
fi

for tfm in ranger mc yazi nnn lf; do
    if command -v "$tfm" &>/dev/null; then
        exec "$TERM_EMU" -e "$tfm" "$TARGET_DIR"
    fi
done

notify-send "File Manager" "No supported file manager found." 2>/dev/null || true
exit 1
