#!/usr/bin/env bash
# Universal Desktop Search Launcher
# Supports: Catfish, FSearch, KFind, GNOME Search, Rofi file search

SEARCH_APPS=(
    "catfish"
    "fsearch"
    "kfind"
    "gnome-search-tool"
)

for app in "${SEARCH_APPS[@]}"; do
    if command -v "$app" &>/dev/null; then
        nohup "$app" >/dev/null 2>&1 &
        exit 0
    fi
done

# Fallback to rofi file search
if command -v rofi &>/dev/null; then
    exec rofi -show filebrowser
fi

notify-send "Search Tool" "No desktop search tool found. Install catfish or fsearch." 2>/dev/null || true
exit 1
