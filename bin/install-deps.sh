#!/usr/bin/env bash
set -euo pipefail

echo "🚀 Starting Multi-Distro Qtile & Desktop Dependencies Installer..."

# 1. Detect Ubuntu release and set dynamic library dependencies (t64 vs legacy)
DYNAMIC_APT_PACKAGES=()
if command -v lsb_release &>/dev/null; then
    DISTRO_CODENAME=$(lsb_release -cs)
fi

# Noble (24.04) and newer releases (e.g., 26.04) use t64 transitions
if [[ "${DISTRO_CODENAME:-}" =~ ^(noble|resolute)$ ]] || apt-cache show libglib2.0-0t64 &>/dev/null; then
    DYNAMIC_APT_PACKAGES+=(
        "libglib2.0-0t64"
        "libpango-1.0-0"
        "libpangocairo-1.0-0"
        "libpangoft2-1.0-0"
    )
else
    DYNAMIC_APT_PACKAGES+=(
        "libglib2.0-0"
        "libpango-1.0-0"
        "libpangocairo-1.0-0"
        "pangoxft-1.0-0"
    )
fi

# Core GUI, CLI tools, utilities, and audio stack
CORE_APT_PACKAGES=(
    # Core Terminal & Shell
    "kitty"
    "git"
    "jq"
    "zsh"
    "htop"
    "curl"
    "openssh-client"
    "procps"
    "clamav" 
    "clamav-daemon" 
    "rkhunter"
    "chkrootkit"
    "playerctl"
    "fonts-jetbrains-mono"
    "fonts-font-awesome" 
    "fonts-powerline"
    
    # C/Python Headers & Cairo Build Dependencies
    "python3-pip"
    "python3-venv"
    "python3-dev"
    "libgirepository1.0-dev"
    "libcairo2-dev"
    
    # Rofi, Desktop Utilities & Graphics
    "rofi"
    "feh"
    "brightnessctl"
    "libnotify-bin"
    "x11-xserver-utils"
    "papirus-icon-theme"
    "i3lock"
    "arandr"
    
    # PipeWire & WirePlumber Audio Stack
    "pipewire"
    "pipewire-audio"
    "pipewire-alsa"
    "pipewire-pulse"
    "wireplumber"
)

echo "📦 Updating APT cache..."
sudo apt update

echo "📦 Installing core system dependencies..."
sudo apt install -y "${CORE_APT_PACKAGES[@]}" "${DYNAMIC_APT_PACKAGES[@]}"

# 2. Install/Update Astral UV Package Manager
echo "⚡ Installing/Updating UV package manager..."
curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"

# 3. Install Qtile, qtile-extras, and mypy into isolated UV environment
echo "🐍 Installing Qtile, qtile-extras, and mypy via uv tool..."
uv tool install --force \
  --with qtile-extras \
  --with mypy \
  --with dbus-fast \
  "qtile[widgets]"

# 4. Link internal mypy and stubtest binaries so `qtile check` works cleanly
echo "🔗 Setting up PATH binaries for Qtile type checking..."
mkdir -p "$HOME/.local/bin"
ln -sf "$HOME/.local/share/uv/tools/qtile/bin/mypy" "$HOME/.local/bin/mypy"
ln -sf "$HOME/.local/share/uv/tools/qtile/bin/stubtest" "$HOME/.local/bin/stubtest"

# 5. Audio Stack Service Initialization
echo "🔊 Configuring PipeWire & WirePlumber user services..."
rm -rf ~/.local/state/wireplumber/

systemctl --user daemon-reload
systemctl --user --now enable pipewire pipewire-pulse wireplumber || true
systemctl --user restart pipewire pipewire-pulse wireplumber || true

# 6. Generate Sudoers Rules for Services
SUDO_SCRIPT="${HOME}/.config/qtile/bin/make_sudoer.sh"

if [ -f "$SUDO_SCRIPT" ]; then
    echo "🔑 Configuring passwordless systemctl permissions for installed services..."
    sudo "$SUDO_SCRIPT"
else
    echo "⚠️  Sudoer generator script not found at $SUDO_SCRIPT (skipping)"
fi

# 7. Install Oh-My-Zsh & Powerlevel10k Theme (Non-Interactive)
echo "🐚 Installing Oh-My-Zsh & Powerlevel10k theme..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

if [ -f "$HOME/.zshrc" ]; then
    cp "$HOME/.zshrc" "$HOME/.zshrc.old"
    sed -i 's|ZSH_THEME=".*"|ZSH_THEME="powerlevel10k/powerlevel10k"|' "$HOME/.zshrc"
fi

# 8. Run Git Configuration (Only if not already set up)
GIT_SETUP_SCRIPT="${HOME}/.config/qtile/bin/setup-git.sh"

echo "⚙️ Checking Git configuration..."
GIT_USER_NAME=$(git config --global user.name || true)
GIT_USER_EMAIL=$(git config --global user.email || true)

if [ -n "$GIT_USER_NAME" ] && [ -n "$GIT_USER_EMAIL" ]; then
    echo "✅ Git profile already configured for: $GIT_USER_NAME <$GIT_USER_EMAIL>"
elif [ -f "$GIT_SETUP_SCRIPT" ]; then
    echo "🔧 Running interactive Git setup script..."
    chmod +x "$GIT_SETUP_SCRIPT"
    "$GIT_SETUP_SCRIPT"
else
    echo "⚠️ Git profile missing, but setup script not found at $GIT_SETUP_SCRIPT"
fi

# 9. ClamAV Update
echo "📦 Updating ClamAV definitions..."
sudo systemctl stop clamav-freshclam || true
sudo freshclam || true
sudo systemctl start clamav-freshclam || true

# 10. RKHunter Update
echo "📦 Updating RKHunter database..."
sudo rkhunter --propupd || true
sudo rkhunter --update || true

echo "🔤 Installing JetBrains Mono & Nerd Font Symbols..."

mkdir -p "$HOME/.local/share/fonts"
if [ ! -f "$HOME/.local/share/fonts/SymbolsNerdFontMono-Regular.ttf" ]; then
    curl -fLo "$HOME/.local/share/fonts/NerdFontsSymbolsOnly.zip" \
      https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/NerdFontsSymbolsOnly.zip
    unzip -o "$HOME/.local/share/fonts/NerdFontsSymbolsOnly.zip" -d "$HOME/.local/share/fonts/"
    rm -f "$HOME/.local/share/fonts/NerdFontsSymbolsOnly.zip"
    fc-cache -fv
fi


echo "✅ Installation complete across all detected packages!"
