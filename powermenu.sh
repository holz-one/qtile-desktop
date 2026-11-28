#!/usr/bin/env bash

export PATH="$HOME/.local/bin:$PATH"

# Options with icons
options="󰌾 Lock\n󰍃 Logout\n󰑐 Reboot\n󰐥 Shutdown"

chosen=$(echo -e "$options" | rofi -dmenu -i -p "System" -theme ~/.config/qtile/powermenu.rasi)

case "$chosen" in
    *Lock*)
        if [ -f ~/.config/qtile/wp/lockscreen.png ]; then
            i3lock -i ~/.config/qtile/wp/lockscreen.png
        else
            i3lock -c 000000
        fi
        ;;
    *Logout*)
        if command -v qtile &>/dev/null; then
            qtile cmd-obj -o cmd -f shutdown
        else
            killall qtile 2>/dev/null || true
        fi
        ;;
    *Reboot*)
        systemctl reboot
        ;;
    *Shutdown*)
        systemctl poweroff
        ;;
esac
