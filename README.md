# qtile-desktop
![Qtile-Desktop](./wp/bg.jpeg)


My personal Qtile window manager configuration. This repository contains my complete desktop environment setup, optimized for efficiency with custom scripting, multi-distro compatibility (Ubuntu, Lubuntu, Debian, and DietPi), and modular configurations.

---

## Recent Updates

* **Multi-Distro Compatibility:** Fully ported and tested for Ubuntu, Lubuntu, and DietPi (x86_64 and ARM/SBCs like Raspberry Pi / Orange Pi).
* **Universal App Launchers:** Modular shell scripts automatically detect installed applications across different desktop environments:
  * **File Managers:** `pcmanfm-qt` (Lubuntu), `pcmanfm` (DietPi/LXDE), `thunar`, `nautilus`, `nemo`, `dolphin`, or Rofi filebrowser.
  * **Web Browsers:** `firefox`, `chromium`, `google-chrome`, `brave`, `falkon`, `epiphany`, `midori`, etc.
  * **Calculators:** `galculator` (Lubuntu/LXQt), `gnome-calculator`, `kcalc`, `qalculate`, `xcalc`, terminal `qalc`/`bc`.
  * **Media Players:** `vlc`, `celluloid`, `mpv`, `audacious`, `qmmp`, `strawberry`, `clementine`, `parole`.
  * **Audio Control:** Dynamic fallback supporting PipeWire (`wpctl`), PulseAudio (`pactl`), and ALSA (`amixer`).
  * **Settings:** Modular launcher for `lxqt-config`, `xfce4-settings-manager`, `gnome-control-center`, or Rofi control center.
* **Display Manager & Startx Integration:** Includes universal `/usr/local/bin/qtile-session` and `/usr/share/xsessions/qtile.desktop` so any user can log in via SDDM, LightDM, GDM, or `startx` on console systems like DietPi.
* **Bug Fixes:** Fixed broken package dependencies (`pangoxft-1.0-0`), `$HOST` unbound variable crashes in bash, autostart typo (`pipewire-pilse`), missing C build headers for UV on ARM, and path expansion bugs.

---

## Directory Overview

```text
├── config.py             # Core Qtile configuration & keybindings
├── bin/                  # Executable utility & launcher scripts
│   ├── appimage_install.sh # AppImage extraction and sandbox wrapper
│   ├── autostart.sh        # Startup script for applets, audio, and wallpaper
│   ├── brightness.sh       # Backlight and Apple keyboard brightness control
│   ├── browser.sh          # Universal web browser launcher
│   ├── calculator.sh       # Universal calculator launcher
│   ├── files.sh            # Universal file manager launcher
│   ├── install-deps.sh     # Multi-distro dependency installer
│   ├── mail.sh             # Universal email client launcher
│   ├── make_sudoer.sh      # Service permissions generator
│   ├── mediaplayer.sh      # Universal media player launcher
│   ├── remove-snap.sh      # Snap removal & Flatpak configuration
│   ├── screenshot.sh       # Screenshot capture tool
│   ├── search.sh           # File and desktop search launcher
│   ├── settings.sh         # System settings launcher
│   ├── setup-git.sh        # Git identity and performance setup
│   ├── sound.sh            # Universal audio controller (wpctl, pactl, amixer)
│   └── sysinfo.sh          # System info and diagnostic overview
├── wp/                   # AI generated images used in Rofi launchers & wallpaper
├── system-conf/          # System session configs for /usr/share/xsessions and /etc
│   ├── qtile-session       # Universal display manager runner
│   ├── qtile.desktop       # Desktop session entry
│   └── rkhunter.conf       # Rootkit Hunter configuration
├── *.sh                  # Rofi menu scripts (Docker, Dev Services, Ollama, Power)
├── *.rasi                # Rofi theme files
├── README.md             # Repository documentation
└── LICENSE               # MIT License
```

## 🚀 Installation & Setup

### 1. Clone the Repository

Clone this repository directly into your user config directory:

```bash
git clone git@github.com:holz-one/qtile-desktop.git ~/.config/qtile
```

Or via HTTPS:

```bash
git clone https://github.com/holz-one/qtile-desktop.git ~/.config/qtile
```

### 2. Run the Dependency Installer

Navigate into your directory, make all shell scripts executable, and run the dependency installer:

```bash
cd ~/.config/qtile
chmod +x *.sh bin/*.sh system-conf/qtile-session
./bin/install-deps.sh
```

The script automatically detects your distribution (Ubuntu, Lubuntu, Debian, or DietPi) and CPU architecture (`x86_64`, `aarch64`, `armv7l`). It will:
- Install essential C build tools and Cairo/Pango/GLib development headers.
- Install Astral UV and install `qtile[widgets]`, `qtile-extras`, `mypy`, and `dbus-fast`.
- Install desktop tools (`rofi`, `feh`, `brightnessctl`, `playerctl`, `kitty`/terminals).
- Configure `/usr/local/bin/qtile-session` and `/usr/share/xsessions/qtile.desktop`.
- Set up `~/.xinitrc` for `startx` on console/DietPi systems.
- Download and configure JetBrains Mono and Nerd Font Symbols.

### 3. Generate Service Permissions

Allow `devsrv.sh` to start and stop development services without password prompts:

```bash
sudo ./bin/make_sudoer.sh
```

### 4. Starting Qtile

- **On Lubuntu / Ubuntu Desktop:** Log out, choose **"Qtile (uv)"** from the session list in SDDM / LightDM, and log in.
- **On DietPi (Console / No Display Manager):** Run `startx`. Qtile will start automatically using `~/.xinitrc`.

---

## ⌨️ Useful Keybindings

### Hardware Function & Media Keys

Configured across MacBook Mid-2012, MSI Katana, SEMICO USB Keyboard, and Microsoft Nano Transceiver v2.0:

| Keybinding | Action | Description |
| :--- | :--- | :--- |
| **XF86AudioRaiseVolume** | `./bin/sound.sh up` | Raise audio volume (+5%) |
| **XF86AudioLowerVolume** | `./bin/sound.sh down` | Lower audio volume (-5%) |
| **XF86AudioMute** | `./bin/sound.sh mute` | Toggle audio mute |
| **XF86AudioMicMute** | `./bin/sound.sh mic-mute` | Toggle microphone mute |
| **XF86MonBrightnessUp** | `./bin/brightness.sh up` | Increases backlight (+5%) |
| **XF86MonBrightnessDown** | `./bin/brightness.sh down` | Decreases backlight (-5%) |
| **XF86KbdBrightnessUp** | `./bin/brightness.sh macup` | Increases keyboard backlight (+5%) |
| **XF86KbdBrightnessDown** | `./bin/brightness.sh macdown` | Decreases keyboard backlight (-5%) |
| **XF86AudioPlay** | `playerctl play-pause` | Play / Pause active media |
| **XF86AudioNext** | `playerctl next` | Skip to next track |
| **XF86AudioPrev** | `playerctl previous` | Skip to previous track |
| **XF86AudioStop** | `playerctl stop` | Stop playback |
| **XF86Eject** | `./powermenu.sh` | Power Menu |
| **XF86LaunchA** | Next Layout | Switch Qtile Layout |
| **XF86LaunchB** | `./rofi_apps.sh` | Launcher Hub for Rofi Scripts |
| **XF86HomePage** | `./bin/browser.sh` | Launch default or available web browser |
| **XF86Tools** / **XF86AudioMedia** | `./bin/mediaplayer.sh` | Launch VLC, Celluloid, MPV, QMMP, etc. |
| **XF86Explorer** | `./bin/files.sh` | Launch File Manager (PCManFM, Thunar, etc.) |
| **XF86Calculator** | `./bin/calculator.sh` | Launch Galculator, GNOME Calc, KCalc, etc. |
| **XF86Search** | `./bin/search.sh` | Launch Catfish, FSearch, or search tool |
| **XF86Mail** | `./bin/mail.sh` | Launch Thunderbird, Geary, or email client |
| **Mod + F21** | `./bin/settings.sh` | Launch LXQt, XFCE, GNOME, or modular settings |
| **Print** | `./bin/screenshot.sh` | Full screen screenshot |
| **Shift + Print** | `./bin/screenshot.sh select` | Area selection screenshot |

### Application & Rofi Shortcuts

| Keybinding | Target Script / Action | Description |
| :--- | :--- | :--- |
| `Super + Return` | `terminal` | Launch terminal (`kitty`, `alacritty`, `qterminal`) |
| `Super + Backspace` | Scratchpad | Toggle dropdown scratchpad terminal |
| `Super + B` | `./bin/browser.sh` | Quick launch web browser |
| `Super + E` | `./bin/files.sh` | Quick launch file manager |
| `Super + C` | `./bin/calculator.sh` | Quick launch calculator |
| `Super + M` | `./bin/mediaplayer.sh` | Quick launch media player |
| `Super + D` | `rofi -show drun` | Rofi Application launcher |
| `Super + Shift + D` | `./docker.sh` | Rofi Docker container manager |
| `Super + Control + D` | `./devsrv.sh` | Services and Game Mode manager |
| `Super + Alt + D` | `./appimage.sh` | Rofi AppImage launcher |
| `Super + S` | `rofi -show ssh` | Rofi SSH session launcher |
| `Super + Shift + S` | `./scanner-avm.sh` | ClamAV / RKHunter malware scanner |
| `Super + O` | `./ollama-ai.sh` | Rofi Ollama AI model launcher |
| `Super + P` | `arandr` | Display monitor configuration |

---

## 🎨 Wallpapers & Images

All images in `./wp` have been generated with Google Gemini for Rofi menus and desktop wallpapers.

## 📝 License

Distributed under the MIT License. See [LICENSE](file:///home/kholz/.config/qtile/LICENSE) for details.
