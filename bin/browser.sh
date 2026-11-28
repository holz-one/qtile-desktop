#!/usr/bin/env bash
# Universal Web Browser Launcher
# Supports: Firefox, Chromium, Chrome, Brave, Edge, Falkon, Epiphany, Midori, Floorp, Librewolf, etc.

TARGET_URL="${1:-}"

# Check $BROWSER if set and executable
if [ -n "$BROWSER" ] && command -v "$BROWSER" &>/dev/null; then
    nohup "$BROWSER" ${TARGET_URL:+"$TARGET_URL"} >/dev/null 2>&1 &
    exit 0
fi

# Check system default alternative (x-www-browser on Debian/Ubuntu/DietPi)
if command -v x-www-browser &>/dev/null; then
    nohup x-www-browser ${TARGET_URL:+"$TARGET_URL"} >/dev/null 2>&1 &
    exit 0
fi

# Known browsers in order of preference
BROWSERS=(
    "firefox"
    "chromium"
    "chromium-browser"
    "google-chrome"
    "google-chrome-stable"
    "brave-browser"
    "brave"
    "microsoft-edge"
    "microsoft-edge-stable"
    "falkon"
    "epiphany-browser"
    "epiphany"
    "midori"
    "zen-browser"
    "floorp"
    "librewolf"
    "vivaldi"
    "vivaldi-stable"
    "opera"
)

for b in "${BROWSERS[@]}"; do
    if command -v "$b" &>/dev/null; then
        nohup "$b" ${TARGET_URL:+"$TARGET_URL"} >/dev/null 2>&1 &
        exit 0
    fi
done

# Fallback to xdg-open
if command -v xdg-open &>/dev/null; then
    nohup xdg-open "${TARGET_URL:-https://duckduckgo.com}" >/dev/null 2>&1 &
    exit 0
fi

# Terminal browser fallback
TERM_EMU="${TERMINAL:-kitty}"
if ! command -v "$TERM_EMU" &>/dev/null; then
    for t in alacritty qterminal xfce4-terminal lxterminal xterm; do
        if command -v "$t" &>/dev/null; then
            TERM_EMU="$t"
            break
        fi
    done
fi

for tb in lynx w3m links; do
    if command -v "$tb" &>/dev/null; then
        exec "$TERM_EMU" -e "$tb" "${TARGET_URL:-https://duckduckgo.com}"
    fi
done

notify-send "Web Browser" "No supported web browser found." 2>/dev/null || true
exit 1
