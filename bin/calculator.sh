#!/usr/bin/env bash
# Universal Calculator Launcher
# Supports: galculator (Lubuntu/LXQt), gnome-calculator (Ubuntu/GNOME),
# kcalc (KDE), qalculate-gtk/qt, speedcrunch, xcalc, mate-calc,
# and terminal fallbacks (qalc, bc, python3).

CALCULATORS=(
    "galculator"
    "gnome-calculator"
    "kcalc"
    "qalculate-gtk"
    "qalculate-qt"
    "speedcrunch"
    "mate-calc"
    "xcalc"
)

for calc in "${CALCULATORS[@]}"; do
    if command -v "$calc" &>/dev/null; then
        nohup "$calc" >/dev/null 2>&1 &
        exit 0
    fi
done

# Terminal Calculator Fallback in floating window
TERM_EMU="${TERMINAL:-kitty}"
if ! command -v "$TERM_EMU" &>/dev/null; then
    for t in alacritty qterminal xfce4-terminal lxterminal xterm; do
        if command -v "$t" &>/dev/null; then
            TERM_EMU="$t"
            break
        fi
    done
fi

if command -v qalc &>/dev/null; then
    exec "$TERM_EMU" -T "Floating Terminal" -e qalc
elif command -v bc &>/dev/null; then
    exec "$TERM_EMU" -T "Floating Terminal" -e bc -l
elif command -v python3 &>/dev/null; then
    exec "$TERM_EMU" -T "Floating Terminal" -e python3 -q
fi

notify-send "Calculator" "No calculator found. Install galculator or gnome-calculator." 2>/dev/null || true
exit 1
