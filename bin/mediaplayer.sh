#!/usr/bin/env bash
# Universal Media Player Launcher
# Supports: VLC, Celluloid, MPV, Audacious, QMMP, Strawberry, Clementine, Rhythmbox, Parole, Totem, etc.

TARGET_FILE="${1:-}"

MEDIA_PLAYERS=(
    "vlc"
    "celluloid"
    "mpv"
    "audacious"
    "qmmp"
    "strawberry"
    "clementine"
    "rhythmbox"
    "parole"
    "totem"
    "quodlibet"
)

for player in "${MEDIA_PLAYERS[@]}"; do
    if command -v "$player" &>/dev/null; then
        if [ "$player" = "mpv" ]; then
            nohup mpv --player-operation-mode=pseudo-gui ${TARGET_FILE:+"$TARGET_FILE"} >/dev/null 2>&1 &
        else
            nohup "$player" ${TARGET_FILE:+"$TARGET_FILE"} >/dev/null 2>&1 &
        fi
        exit 0
    fi
done

# Terminal music player fallback
TERM_EMU="${TERMINAL:-kitty}"
if ! command -v "$TERM_EMU" &>/dev/null; then
    for t in alacritty qterminal xfce4-terminal lxterminal xterm; do
        if command -v "$t" &>/dev/null; then
            TERM_EMU="$t"
            break
        fi
    done
fi

for tplayer in cmus ncmpcpp mocp; do
    if command -v "$tplayer" &>/dev/null; then
        exec "$TERM_EMU" -T "Floating Terminal" -e "$tplayer"
    fi
done

notify-send "Media Player" "No media player found. Install vlc, mpv, or celluloid." 2>/dev/null || true
exit 1
