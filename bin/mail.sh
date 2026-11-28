#!/usr/bin/env bash
# Universal Email Client Launcher
# Supports: Thunderbird, Betterbird, Geary, Claws-Mail, KMail, Evolution, Mailspring, xdg-email.

CLIENTS=(
    "thunderbird"
    "betterbird"
    "geary"
    "claws-mail"
    "kmail"
    "evolution"
    "mailspring"
)

for client in "${CLIENTS[@]}"; do
    if command -v "$client" &>/dev/null; then
        nohup "$client" >/dev/null 2>&1 &
        exit 0
    fi
done

if command -v xdg-email &>/dev/null; then
    nohup xdg-email >/dev/null 2>&1 &
    exit 0
fi

# Terminal email client fallback
TERM_EMU="${TERMINAL:-kitty}"
if ! command -v "$TERM_EMU" &>/dev/null; then
    for t in alacritty qterminal xfce4-terminal lxterminal xterm; do
        if command -v "$t" &>/dev/null; then
            TERM_EMU="$t"
            break
        fi
    done
fi

for tc in neomutt mutt alpine; do
    if command -v "$tc" &>/dev/null; then
        exec "$TERM_EMU" -T "Floating Terminal" -e "$tc"
    fi
done

notify-send "Email Client" "No email client found. Install thunderbird or geary." 2>/dev/null || true
exit 1
