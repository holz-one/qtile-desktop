#!/usr/bin/env bash
#
# Complete Snap Removal & Flatpak Migration Script
# Supports: Ubuntu 24.04 LTS & Ubuntu 26.04 LTS
#

set -e

echo "=== Step 1: Installing Flatpak & Software Support ==="
sudo apt update
sudo apt install -y flatpak gnome-software-plugin-flatpak gnome-software-plugin-deb
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "=== Step 2: Stopping & Disabling Snap Services ==="
sudo systemctl disable --now snapd.service snapd.socket snapd.seeded.service 2>/dev/null || true
sudo systemctl mask snapd.service 2>/dev/null || true

echo "=== Step 3: Dynamic Snap Uninstallation ==="
# Loop until 'snap list' yields no active packages, ensuring base snaps like core24/core26 are removed last
while [ "$(snap list 2>/dev/null | tail -n +2 | wc -l)" -gt 0 ]; do
    for snap_pkg in $(snap list 2>/dev/null | tail -n +2 | awk '{print $1}'); do
        echo "Removing snap package: ${snap_pkg}..."
        sudo snap remove --purge "$snap_pkg" 2>/dev/null || true
    done
done

echo "=== Step 4: Purging Snapd Package & Leftovers ==="
sudo apt purge --autoremove -y snapd
sudo rm -rf /snap /var/snap /var/lib/snapd /var/cache/snapd ~/snap

echo "=== Step 5: Pinning APT to Permanently Ban Snapd ==="
sudo tee /etc/apt/preferences.d/nosnap.pref > /dev/null << 'EOF'
Package: snapd
Pin: release a=*
Pin-Priority: -10
EOF

# Hold snapd in dpkg state as an extra layer of protection
sudo apt-mark hold snapd 2>/dev/null || true

echo "=== Step 6: Cleaning Package Manager Cache ==="
sudo apt update
sudo apt autoremove --purge -y

echo "========================================================="
echo " Complete! Snap has been purged and Flatpak is configured."
echo " Please reboot your system to apply all path changes."
echo "========================================================="
