#!/usr/bin/env bash
# Universal System Settings Launcher
# Supports: Lubuntu (lxqt-config), XFCE (xfce4-settings-manager),
# GNOME (gnome-control-center), KDE (systemsettings), MATE (mate-control-center),
# Cinnamon (cinnamon-settings), or modular settings applets via Rofi fallback.

SETTINGS_MANAGERS=(
    "lxqt-config"
    "xfce4-settings-manager"
    "gnome-control-center"
    "systemsettings"
    "mate-control-center"
    "cinnamon-settings"
)

for sm in "${SETTINGS_MANAGERS[@]}"; do
    if command -v "$sm" &>/dev/null; then
        nohup "$sm" >/dev/null 2>&1 &
        exit 0
    fi
done

# Fallback: Rofi menu offering individual settings apps
if command -v rofi &>/dev/null; then
    OPTIONS=""
    command -v arandr &>/dev/null && OPTIONS+="🖥️  Display (arandr)\n"
    command -v pavucontrol &>/dev/null && OPTIONS+="🔊 Audio (pavucontrol)\n"
    command -v pavucontrol-qt &>/dev/null && OPTIONS+="🔊 Audio (pavucontrol-qt)\n"
    command -v nm-connection-editor &>/dev/null && OPTIONS+="🌐 Network Connections\n"
    command -v blueman-manager &>/dev/null && OPTIONS+="📶 Bluetooth Manager\n"

    if [ -n "$OPTIONS" ]; then
        CHOSEN=$(echo -e "$OPTIONS" | rofi -dmenu -i -p "Settings")
        case "$CHOSEN" in
            *"Display"*) nohup arandr >/dev/null 2>&1 & exit 0 ;;
            *"Audio (pavucontrol)"*) nohup pavucontrol >/dev/null 2>&1 & exit 0 ;;
            *"Audio (pavucontrol-qt)"*) nohup pavucontrol-qt >/dev/null 2>&1 & exit 0 ;;
            *"Network"*) nohup nm-connection-editor >/dev/null 2>&1 & exit 0 ;;
            *"Bluetooth"*) nohup blueman-manager >/dev/null 2>&1 & exit 0 ;;
        esac
    fi
fi

notify-send "Settings" "No settings manager found." 2>/dev/null || true
exit 1
