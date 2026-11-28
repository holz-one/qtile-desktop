#!/usr/bin/env bash
set -euo pipefail

echo "🚀 Starting Universal Qtile & Desktop Dependencies Installer..."
echo "Supported Systems: Ubuntu, Lubuntu, Debian, DietPi (x86_64, aarch64, armv7l)"

# -------------------------------------------------------------
# 1. Distro & Architecture Detection
# -------------------------------------------------------------
ARCH=$(uname -m)
DISTRO_ID="unknown"
DISTRO_CODENAME="unknown"

if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    DISTRO_ID="${ID:-unknown}"
    DISTRO_CODENAME="${VERSION_CODENAME:-${UBUNTU_CODENAME:-unknown}}"
elif command -v lsb_release &>/dev/null; then
    DISTRO_ID=$(lsb_release -si | tr '[:upper:]' '[:lower:]')
    DISTRO_CODENAME=$(lsb_release -cs)
fi

echo "🖥️  Detected OS: $DISTRO_ID ($DISTRO_CODENAME) | Architecture: $ARCH"

# Helper function to install packages safely without failing if one package name is unavailable
install_available_pkgs() {
    local pkgs=()
    for pkg in "$@"; do
        if apt-cache show "$pkg" &>/dev/null; then
            pkgs+=("$pkg")
        fi
    done
    if [ ${#pkgs[@]} -gt 0 ]; then
        sudo apt install -y "${pkgs[@]}"
    fi
}

echo "📦 Updating APT cache..."
sudo apt update

# -------------------------------------------------------------
# 2. Core Build & Development Headers (Crucial for UV wheel compilation on ARM/DietPi/Lubuntu)
# -------------------------------------------------------------
echo "🔨 Installing C/Python build tools and compilation dependencies..."
CORE_BUILD_PACKAGES=(
    "build-essential"
    "pkg-config"
    "libffi-dev"
    "libcairo2-dev"
    "python3-dev"
    "python3-pip"
    "python3-venv"
    "libdbus-1-dev"
    "unzip"
    "curl"
    "git"
    "jq"
    "htop"
    "procps"
    "zsh"
)
install_available_pkgs "${CORE_BUILD_PACKAGES[@]}"

# GObject introspection dev package variant
if apt-cache show libgirepository1.0-dev &>/dev/null; then
    sudo apt install -y libgirepository1.0-dev
elif apt-cache show libgirepository-2.0-dev &>/dev/null; then
    sudo apt install -y libgirepository-2.0-dev
fi

# -------------------------------------------------------------
# 3. Dynamic GLib and Pango Packages (Handles 64-bit time_t transition and legacy distros)
# -------------------------------------------------------------
echo "📚 Installing GLib and Pango libraries..."
PANGO_GLIB_PACKAGES=(
    "libglib2.0-0t64"
    "libglib2.0-0"
    "libpango-1.0-0"
    "libpangocairo-1.0-0"
    "libpangoft2-1.0-0"
    "libpangoxft-1.0-0"
)
install_available_pkgs "${PANGO_GLIB_PACKAGES[@]}"

# -------------------------------------------------------------
# 4. X11 Server, Window Manager Tools & Utilities
# -------------------------------------------------------------
echo "🖥️  Installing X11, Desktop utilities & GUI tools..."
X11_DESKTOP_PACKAGES=(
    "xserver-xorg"
    "xinit"
    "x11-xserver-utils"
    "rofi"
    "feh"
    "brightnessctl"
    "libnotify-bin"
    "papirus-icon-theme"
    "i3lock"
    "arandr"
    "playerctl"
    "fonts-jetbrains-mono"
    "fonts-font-awesome"
    "fonts-powerline"
)
install_available_pkgs "${X11_DESKTOP_PACKAGES[@]}"

# Terminal emulator: prefer kitty, fallback to alacritty or qterminal if kitty unavailable
if apt-cache show kitty &>/dev/null; then
    sudo apt install -y kitty
elif apt-cache show alacritty &>/dev/null; then
    sudo apt install -y alacritty
elif apt-cache show qterminal &>/dev/null; then
    sudo apt install -y qterminal
fi

# Audio Stack: install PipeWire / WirePlumber where available, plus ALSA/Pulse utilities for DietPi/Lubuntu
echo "🔊 Installing Audio stack..."
AUDIO_PACKAGES=(
    "pipewire"
    "pipewire-audio"
    "pipewire-alsa"
    "pipewire-pulse"
    "wireplumber"
    "alsa-utils"
    "pulseaudio-utils"
    "pavucontrol"
    "pavucontrol-qt"
)
install_available_pkgs "${AUDIO_PACKAGES[@]}"

# System Security & Diagnostics (optional tools)
echo "🛡️ Installing security and scanner packages..."
SECURITY_PACKAGES=(
    "clamav"
    "clamav-daemon"
    "rkhunter"
    "chkrootkit"
    "fastfetch"
)
install_available_pkgs "${SECURITY_PACKAGES[@]}"

# -------------------------------------------------------------
# 5. Install Astral UV Package Manager
# -------------------------------------------------------------
echo "⚡ Installing / Updating Astral UV package manager..."
curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"

# -------------------------------------------------------------
# 6. Install Qtile, qtile-extras, and mypy via UV tool
# -------------------------------------------------------------
echo "🐍 Installing Qtile, qtile-extras, and mypy into isolated UV environment..."
"$HOME/.local/bin/uv" tool install --force \
  --with qtile-extras \
  --with mypy \
  --with dbus-fast \
  "qtile[widgets]"

# -------------------------------------------------------------
# 7. Setup Type Checking & User Binaries in PATH
# -------------------------------------------------------------
echo "🔗 Setting up PATH binaries and type checking links..."
mkdir -p "$HOME/.local/bin"

QTILE_UV_DIR="$HOME/.local/share/uv/tools/qtile/bin"
if [ -d "$QTILE_UV_DIR" ]; then
    [ -f "$QTILE_UV_DIR/mypy" ] && ln -sf "$QTILE_UV_DIR/mypy" "$HOME/.local/bin/mypy"
    [ -f "$QTILE_UV_DIR/stubtest" ] && ln -sf "$QTILE_UV_DIR/stubtest" "$HOME/.local/bin/stubtest"
fi

# Ensure ~/.profile and ~/.xsessionrc export ~/.local/bin
for RC_FILE in "$HOME/.profile" "$HOME/.xsessionrc" "$HOME/.bashrc"; do
    if [ -f "$RC_FILE" ]; then
        if ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$RC_FILE"; then
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$RC_FILE"
        fi
    fi
done

# Create ~/.xinitrc for DietPi / startx users
if [ ! -f "$HOME/.xinitrc" ]; then
    cat <<'EOF' > "$HOME/.xinitrc"
#!/usr/bin/env bash
export PATH="$HOME/.local/bin:$PATH"
exec /usr/local/bin/qtile-session
EOF
    chmod +x "$HOME/.xinitrc"
fi

# -------------------------------------------------------------
# 8. Install System-Wide Qtile Session & Desktop Entry
# -------------------------------------------------------------
echo "🖥️  Installing system session files for SDDM, LightDM, and GDM..."
CONFIG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SESSION_WRAPPER="$CONFIG_DIR/system-conf/qtile-session"
DESKTOP_ENTRY="$CONFIG_DIR/system-conf/qtile.desktop"

if [ -f "$SESSION_WRAPPER" ]; then
    sudo install -m 0755 "$SESSION_WRAPPER" /usr/local/bin/qtile-session
    echo "✅ Installed /usr/local/bin/qtile-session"
fi

if [ -f "$DESKTOP_ENTRY" ]; then
    sudo mkdir -p /usr/share/xsessions
    sudo install -m 0644 "$DESKTOP_ENTRY" /usr/share/xsessions/qtile.desktop
    echo "✅ Installed /usr/share/xsessions/qtile.desktop"
fi

# -------------------------------------------------------------
# 9. Audio Stack Service Initialization
# -------------------------------------------------------------
echo "🔊 Configuring Audio services..."
if systemctl --user is-system-running &>/dev/null || [ -n "${XDG_RUNTIME_DIR:-}" ]; then
    rm -rf ~/.local/state/wireplumber/ 2>/dev/null || true
    systemctl --user daemon-reload 2>/dev/null || true
    systemctl --user --now enable pipewire pipewire-pulse wireplumber 2>/dev/null || true
    systemctl --user restart pipewire pipewire-pulse wireplumber 2>/dev/null || true
fi

# -------------------------------------------------------------
# 10. Generate Sudoers Rules for Services
# -------------------------------------------------------------
SUDO_SCRIPT="${CONFIG_DIR}/bin/make_sudoer.sh"
if [ -f "$SUDO_SCRIPT" ]; then
    echo "🔑 Configuring passwordless systemctl permissions..."
    sudo bash "$SUDO_SCRIPT"
fi

# -------------------------------------------------------------
# 11. Install Oh-My-Zsh & Powerlevel10k Theme (Non-Interactive)
# -------------------------------------------------------------
echo "🐚 Checking Oh-My-Zsh & Powerlevel10k theme..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended 2>/dev/null || true
fi

P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR" 2>/dev/null || true
fi

if [ -f "$HOME/.zshrc" ]; then
    cp "$HOME/.zshrc" "$HOME/.zshrc.old" 2>/dev/null || true
    sed -i 's|ZSH_THEME=".*"|ZSH_THEME="powerlevel10k/powerlevel10k"|' "$HOME/.zshrc" 2>/dev/null || true
fi

# -------------------------------------------------------------
# 12. Run Git Configuration (Only if not already set up)
# -------------------------------------------------------------
GIT_SETUP_SCRIPT="${CONFIG_DIR}/bin/setup-git.sh"
GIT_USER_NAME=$(git config --global user.name || true)
GIT_USER_EMAIL=$(git config --global user.email || true)

if [ -n "$GIT_USER_NAME" ] && [ -n "$GIT_USER_EMAIL" ]; then
    echo "✅ Git profile already configured for: $GIT_USER_NAME <$GIT_USER_EMAIL>"
elif [ -f "$GIT_SETUP_SCRIPT" ] && [ -t 0 ]; then
    echo "🔧 Running interactive Git setup script..."
    chmod +x "$GIT_SETUP_SCRIPT"
    bash "$GIT_SETUP_SCRIPT"
fi

# -------------------------------------------------------------
# 13. Update Security Databases (ClamAV & RKHunter)
# -------------------------------------------------------------
if command -v freshclam &>/dev/null; then
    echo "📦 Updating ClamAV definitions..."
    sudo systemctl stop clamav-freshclam 2>/dev/null || true
    sudo freshclam 2>/dev/null || true
    sudo systemctl start clamav-freshclam 2>/dev/null || true
fi

if command -v rkhunter &>/dev/null; then
    echo "📦 Updating RKHunter database..."
    sudo rkhunter --propupd 2>/dev/null || true
    sudo rkhunter --update 2>/dev/null || true
fi

# -------------------------------------------------------------
# 14. Nerd Fonts Installation
# -------------------------------------------------------------
echo "🔤 Installing JetBrains Mono & Nerd Font Symbols..."
mkdir -p "$HOME/.local/share/fonts"
if [ ! -f "$HOME/.local/share/fonts/SymbolsNerdFontMono-Regular.ttf" ]; then
    curl -fLo "$HOME/.local/share/fonts/NerdFontsSymbolsOnly.zip" \
      https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/NerdFontsSymbolsOnly.zip
    unzip -o "$HOME/.local/share/fonts/NerdFontsSymbolsOnly.zip" -d "$HOME/.local/share/fonts/"
    rm -f "$HOME/.local/share/fonts/NerdFontsSymbolsOnly.zip"
    fc-cache -fv "$HOME/.local/share/fonts" 2>/dev/null || true
fi

# Ensure all scripts are executable
chmod +x "$CONFIG_DIR"/*.sh "$CONFIG_DIR"/bin/*.sh 2>/dev/null || true

echo "=========================================================="
echo "✅ Installation complete across all detected packages!"
echo "You can now log in via LightDM/SDDM choosing 'Qtile (uv)',"
echo "or run 'startx' on console/DietPi systems."
echo "=========================================================="
