#!/usr/bin/env bash
# Universal System Info Display
# Checks fastfetch, neofetch, neowofetch, inxi, or generates a clean fallback summary.

clear

if command -v fastfetch &>/dev/null; then
    fastfetch
elif command -v neofetch &>/dev/null; then
    neofetch
elif command -v neowofetch &>/dev/null; then
    neowofetch
elif command -v inxi &>/dev/null; then
    inxi -Fz
else
    echo "=============================================="
    echo "            SYSTEM INFORMATION                "
    echo "=============================================="
    echo " Hostname : $(hostname)"
    echo " Kernel   : $(uname -r)"
    echo " Uptime   : $(uptime -p 2>/dev/null || uptime)"
    echo " User     : $USER"
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        echo " OS       : ${PRETTY_NAME:-$NAME}"
    fi
    echo "----------------------------------------------"
    echo " CPU      : $(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | xargs || uname -m)"
    echo " Memory   : $(free -h 2>/dev/null | awk '/^Mem:/ {print $3 "/" $2}')"
    echo " Disk /   : $(df -h / 2>/dev/null | awk 'NR==2 {print $3 "/" $2 " (" $5 " used)"}')"
    echo "=============================================="
fi

echo ""
read -t 30 -n 1 -s -r -p "Press any key to exit (or wait 30s)..." || true
echo ""
exit 0
