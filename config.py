import glob
import os
import shutil
import subprocess
import libqtile.resources
from libqtile import layout, qtile, hook
from libqtile.config import Click, Drag, Group, Key, Match, Screen, ScratchPad, DropDown
from libqtile.lazy import lazy
from libqtile.utils import guess_terminal

# --- WIDGET & BAR EXTENSIONS ---
from libqtile.bar import Bar
from qtile_extras import widget
from qtile_extras.widget.decorations import PowerLineDecoration
from qtile_extras.widget.groupbox2 import GroupBoxRule

# Ensure ~/.local/bin is in PATH for Qtile and all spawned subprocesses
local_bin = os.path.expanduser("~/.local/bin")
if local_bin not in os.environ.get("PATH", ""):
    os.environ["PATH"] = f"{local_bin}:{os.environ.get('PATH', '')}"


@hook.subscribe.client_name_updated
def force_floating_by_title(window):
    if not window or not getattr(window, "name", None):
        return
    if window.name in ("Floating Terminal", "Volume Control"):
        window.floating = True
        screen = getattr(window.qtile, "current_screen", None)
        if not screen:
            return
        width = min(800, max(300, screen.width - 40))
        height = min(600, max(200, screen.height - 40))
        x = screen.x + (screen.width - width) // 2
        y = screen.y + (screen.height - height) // 2
        window.place(x, y, width, height, 0, None)


mod = "mod4"
alt = "mod1"  # Alt key

# Dynamically detect preferred terminal emulator
def detect_terminal():
    for term in ["kitty", "alacritty", "qterminal", "xfce4-terminal", "foot", "lxterminal", "xterm"]:
        if shutil.which(term):
            return term
    return guess_terminal() or "kitty"

terminal = detect_terminal()

CONFIG_DIR = os.path.expanduser("~/.config/qtile")
BIN_DIR = os.path.join(CONFIG_DIR, "bin")

##############
# Rofi menu  #
# ============
APPS = f"rofi -show drun -theme {os.path.join(CONFIG_DIR, 'apps.rasi')}"
DOCKER = os.path.join(CONFIG_DIR, "docker.sh")
DEVSRV = os.path.join(CONFIG_DIR, "devsrv.sh")
SSH = f"rofi -show ssh -theme {os.path.join(CONFIG_DIR, 'ssh.rasi')} -terminal {terminal}"
CLAMAV = os.path.join(CONFIG_DIR, "scanner-avm.sh")
APPIMAGE = os.path.join(CONFIG_DIR, "appimage.sh")
OLLAMA = os.path.join(CONFIG_DIR, "ollama-ai.sh")
POWER = os.path.join(CONFIG_DIR, "powermenu.sh")
ROFI_APPS = os.path.join(CONFIG_DIR, "rofi_apps.sh")

####################
# Scripts launcher #
# ==================
SETTINGS = os.path.join(BIN_DIR, "settings.sh")
FILES = os.path.join(BIN_DIR, "files.sh")
SOUND = os.path.join(BIN_DIR, "sound.sh")
BRIGHT = os.path.join(BIN_DIR, "brightness.sh")
BROWSER = os.path.join(BIN_DIR, "browser.sh")
CALCULATOR = os.path.join(BIN_DIR, "calculator.sh")
MEDIA_PLAYER = os.path.join(BIN_DIR, "mediaplayer.sh")
MAIL = os.path.join(BIN_DIR, "mail.sh")
SEARCH = os.path.join(BIN_DIR, "search.sh")
SCREENSHOT = os.path.join(BIN_DIR, "screenshot.sh")
SYSINFO = f"{terminal} -T 'Floating Terminal' -e {os.path.join(BIN_DIR, 'sysinfo.sh')}"
HTOP = f"{terminal} -T 'Floating Terminal' -e htop"
####################

keys = [
    # ===============================================================
    # ROFI MODE LAUNCHERS
    # ===============================================================
    Key([mod], "d", lazy.spawn(APPS), desc="Rofi Desktop Apps"),
    Key([mod, "shift"], "d", lazy.spawn(DOCKER), desc="Launch Rofi Docker Manager"),
    Key([mod, "control"], "d", lazy.spawn(DEVSRV), desc="Rofi Service Launcher"),
    Key([mod, alt], "d", lazy.spawn(APPIMAGE), desc="Rofi AppImage Launcher"),
    Key([mod], "s", lazy.spawn(SSH), desc="Rofi SSH Launcher"),
    Key([mod, "shift"], "s", lazy.spawn(CLAMAV), desc="Run Rofi Malware Scanner"),
    Key([mod], "o", lazy.spawn(OLLAMA), desc="Rofi Ollama AI Launcher"),
    Key([mod], "p", lazy.spawn("arandr"), desc="arandr Display Config"),

    # Direct Application Shortcuts
    Key([mod], "b", lazy.spawn(BROWSER), desc="Launch Web Browser"),
    Key([mod], "e", lazy.spawn(FILES), desc="Launch File Manager"),
    Key([mod], "c", lazy.spawn(CALCULATOR), desc="Launch Calculator"),
    Key([mod], "m", lazy.spawn(MEDIA_PLAYER), desc="Launch Media Player"),

    # Window Management
    Key([mod, "shift"], "q", lazy.window.kill(), desc="kill focused window"),
    Key([mod, "shift"], "space", lazy.window.toggle_floating(), desc="toggle tiling / floating"),
    Key([mod], "space", lazy.layout.next(), desc="Move window focus to other window"),

    # Focus
    Key([mod], "Left", lazy.layout.left(), desc="Move focus to left"),
    Key([mod], "Right", lazy.layout.right(), desc="Move focus to right"),
    Key([mod], "Down", lazy.layout.down(), desc="Move focus down"),
    Key([mod], "Up", lazy.layout.up(), desc="Move focus up"),

    # Shuffling
    Key([mod, "shift"], "Left", lazy.layout.shuffle_left()),
    Key([mod, "shift"], "Right", lazy.layout.shuffle_right()),
    Key([mod, "shift"], "Down", lazy.layout.shuffle_down()),
    Key([mod, "shift"], "Up", lazy.layout.shuffle_up()),

    # Resizing
    Key([mod, "control"], "Left", lazy.layout.grow_left()),
    Key([mod, "control"], "Right", lazy.layout.grow_right()),
    Key([mod, "control"], "Down", lazy.layout.grow_down()),
    Key([mod, "control"], "Up", lazy.layout.grow_up()),
    Key([mod], "n", lazy.layout.normalize()),

    # Layouts & Fullscreen
    Key([mod], "Tab", lazy.next_layout()),
    Key([mod], "f", lazy.window.toggle_fullscreen()),
    Key([mod, "control"], "r", lazy.reload_config()),

    # Terminal & Scratchpad
    Key([mod], "Return", lazy.spawn(terminal), desc="Launch terminal"),
    Key([mod], "Backspace", lazy.group["scratchpad"].dropdown_toggle("term"), desc="Toggle scratchpad terminal"),

    # ===============================================================
    # HARDWARE MEDIA & VOLUME KEYS
    # ===============================================================
    Key([], "XF86AudioRaiseVolume", lazy.spawn(SOUND + " up"), desc="Raise Volume"),
    Key([], "XF86AudioLowerVolume", lazy.spawn(SOUND + " down"), desc="Lower Volume"),
    Key([], "XF86AudioMute", lazy.spawn(SOUND + " mute"), desc="Toggle Mute"),
    Key([], "XF86AudioMicMute", lazy.spawn(SOUND + " mic-mute"), desc="Toggle Microphone Mute"),

    # ===============================================================
    # BACKLIGHT / BRIGHTNESS CONTROL KEYS
    # ===============================================================
    Key([], "XF86MonBrightnessUp", lazy.spawn(BRIGHT + " up"), desc="Increase Screen Brightness"),
    Key([], "XF86MonBrightnessDown", lazy.spawn(BRIGHT + " down"), desc="Decrease Screen Brightness"),
    Key([], "XF86KbdBrightnessDown", lazy.spawn(BRIGHT + " macdown"), desc="Lower Keyboard Backlight"),
    Key([], "XF86KbdBrightnessUp", lazy.spawn(BRIGHT + " macup"), desc="Raise Keyboard Backlight"),

    # =============================================================
    # MEDIA PLAYBACK CONTROLS (PLAYERCTL)
    # =============================================================
    Key([], "XF86AudioPlay", lazy.spawn("playerctl play-pause"), desc="Play/Pause Media"),
    Key([], "XF86AudioNext", lazy.spawn("playerctl next"), desc="Next Track"),
    Key([], "XF86AudioPrev", lazy.spawn("playerctl previous"), desc="Previous Track"),
    Key([], "XF86AudioStop", lazy.spawn("playerctl stop"), desc="Stop Track"),

    # =============================================================
    # MacBook Mid-2012 - Fn keys
    # =============================================================
    Key([], "XF86Eject", lazy.spawn(POWER), desc="Power Menu"),
    Key([], "XF86LaunchA", lazy.next_layout(), desc="Next Layout"),
    Key([], "XF86LaunchB", lazy.spawn(ROFI_APPS), desc="Rofi Hub Launcher"),

    # ============================================================
    # Predefined App Keys (Microsoft Nano Transceiver, SEMICO, Standard Keyboards)
    # ============================================================
    Key([], "XF86HomePage", lazy.spawn(BROWSER), desc="Launch Web Browser"),
    Key([], "XF86Tools", lazy.spawn(MEDIA_PLAYER), desc="Launch Media Player"),
    Key([], "XF86AudioMedia", lazy.spawn(MEDIA_PLAYER), desc="Launch Media Player"),
    Key([], "XF86Explorer", lazy.spawn(FILES), desc="Launch File Manager"),
    Key([], "XF86Search", lazy.spawn(SEARCH), desc="Launch Search Tool"),
    Key([], "XF86Mail", lazy.spawn(MAIL), desc="Launch Mail Client"),
    Key([], "XF86Calculator", lazy.spawn(CALCULATOR), desc="Launch Calculator"),
    Key([mod], "F21", lazy.spawn(SETTINGS), desc="System Settings"),

    # Screenshots
    Key([], "Print", lazy.spawn(SCREENSHOT), desc="Full Screen Screenshot"),
    Key(["shift"], "Print", lazy.spawn(SCREENSHOT + " select"), desc="Area Screenshot"),
]

# ===================================================================
# WORKSPACE GROUPS & RESISTOR COLOR CODE (1 TO 0)
# ===================================================================
# Standard electronic resistor color code (1=Brown ... 9=White, 0=Black)
# Format: group_name: (band_hex, text_hex, highlight_hex)
RESISTOR_COLORS = {
    "1": ("#8B4513", "#FFFFFF", "#FFFFFF"),  # Brown
    "2": ("#D50000", "#FFFFFF", "#FFFFFF"),  # Red
    "3": ("#FF8C00", "#000000", "#000000"),  # Orange
    "4": ("#FFD600", "#000000", "#000000"),  # Yellow
    "5": ("#2E7D32", "#FFFFFF", "#FFFFFF"),  # Green
    "6": ("#1565C0", "#FFFFFF", "#FFFFFF"),  # Blue
    "7": ("#7B1FA2", "#FFFFFF", "#FFFFFF"),  # Violet
    "8": ("#6E6E6E", "#FFFFFF", "#FFFFFF"),  # Grey
    "9": ("#FFFFFF", "#000000", "#000000"),  # White
    "0": ("#000000", "#FFFFFF", "#FFFFFF"),  # Black
}

GROUP_MATCHES = {
    "8": [Match(wm_class="firefox"), Match(wm_class="chromium"), Match(wm_class="google-chrome")],
    "9": [Match(wm_class="code"), Match(wm_class="vscodium")],
}

groups: list[Group] = [
    Group(name, label=name, matches=GROUP_MATCHES.get(name, []))
    for name in RESISTOR_COLORS
]

# Scratchpad Dropdown Terminal
scratch_term = f"kitty --class=scratchpad" if terminal == "kitty" else f"{terminal} --class=scratchpad"
groups.append(
    ScratchPad("scratchpad", [
        DropDown(
            "term",
            scratch_term,
            opacity=0.95,
            height=0.6,
            width=0.8,
            x=0.1,
            y=0.1,
            on_focus_lost_hide=True
        ),
    ])
)

for i in groups:
    if i.name.isdigit():
        keys.extend([
            Key([mod], i.name, lazy.group[i.name].toscreen(), desc=f"Switch to group {i.name}"),
            Key([mod, "shift"], i.name, lazy.window.togroup(i.name, switch_group=True), desc=f"Move focused window to group {i.name}"),
        ])

# ===================================================================
# RED, WHITE & BLACK COLOR PALETTE
# ===================================================================
COLORS = {
    "bg_dark":    "#000000",
    "panel_dark": "#121212",
    "panel_mid":  "#242424",
    "accent_red": "#FF0033",
    "border_red": "#E60000",
    "text_white": "#FFFFFF",
    "text_dim":   "#888888",
}

katana_slash = {
    "decorations": [
        PowerLineDecoration(
            path="forward_slash", size=11, shift=0,
        )
    ]
}

widget_defaults = dict(
    font="JetBrains Mono, Symbols Nerd Font Mono, Font Awesome 6 Free, sans-serif",
    fontsize=11,
    padding=6,
    foreground=COLORS["text_white"],
)
extension_defaults = widget_defaults.copy()

# ===================================================================
# LAYOUT BORDERS
# ===================================================================
layout_theme = {
    "border_width": 2,
    "margin": 8,
    "border_focus": COLORS["border_red"],
    "border_normal": COLORS["panel_dark"]
}

layouts = [
    layout.Columns(
        **layout_theme,
        border_focus_stack=COLORS["border_red"],
        border_normal_stack=COLORS["panel_dark"],
        num_columns=2,
        insert_position=1
    ),
    layout.MonadTall(
        **layout_theme,
        ratio=0.55,
        new_client_position='after_current'
    ),
    layout.MonadWide(
        **layout_theme,
        ratio=0.60,
    ),
    layout.Bsp(
        **layout_theme,
        fair=False,
    ),
    layout.Matrix(
        **layout_theme,
        columns=2
    ),
    layout.Zoomy(
        **layout_theme,
        column_width=200
    ),
    layout.Max(),
]

# ===================================================================
# BAR & SCREEN CONFIGURATION
# ===================================================================
def build_resistor_groupbox_rules():
    """Build GroupBox2 rules for resistor-coded workspaces (1 to 0) with contrasting text."""
    rules = [
        # Highlight urgent windows clearly on any band
        GroupBoxRule(
            block_border_colour="#FF00FF",
            block_border_width=2,
            line_colour="#FF00FF",
            line_width=3,
            line_position=GroupBoxRule.LINE_BOTTOM,
        ).when(func=lambda _rule, box: bool(box.urgent)),
    ]

    # Focused workspace on current screen: high-contrast border + bottom line
    for name, (_band_hex, _text_hex, highlight_hex) in RESISTOR_COLORS.items():
        rules.append(
            GroupBoxRule(
                block_border_colour=highlight_hex,
                block_border_width=2,
                line_colour=highlight_hex,
                line_width=3,
                line_position=GroupBoxRule.LINE_BOTTOM,
            ).when(screen=GroupBoxRule.SCREEN_THIS, group_name=name)
        )

    # Active workspace on another monitor
    rules.append(
        GroupBoxRule(
            block_border_colour="#888888",
            block_border_width=2,
        ).when(screen=GroupBoxRule.SCREEN_OTHER)
    )

    # Occupied indicator (top bar) for workspaces containing windows
    for name, (_band_hex, _text_hex, highlight_hex) in RESISTOR_COLORS.items():
        rules.append(
            GroupBoxRule(
                line_colour=highlight_hex,
                line_width=2,
                line_position=GroupBoxRule.LINE_TOP,
            ).when(occupied=True, group_name=name)
        )

    # Base resistor band background & guaranteed-visible font color for each group 1-0
    for name, (band_hex, text_hex, _highlight_hex) in RESISTOR_COLORS.items():
        if name == "0":
            # Subtle outline keeps the black (0) band distinct from the dark bar background
            rules.append(
                GroupBoxRule(
                    block_colour=band_hex,
                    text_colour=text_hex,
                    block_corner_radius=2,
                    block_border_width=1,
                    block_border_colour="#444444",
                ).when(group_name=name)
            )
        else:
            rules.append(
                GroupBoxRule(
                    block_colour=band_hex,
                    text_colour=text_hex,
                    block_corner_radius=2,
                ).when(group_name=name)
            )

    return rules


def create_bar_widgets():
    widgets_list = [
        widget.CurrentLayoutIcon(
            background=COLORS["accent_red"],
            scale=0.65,
            use_mask=True,
            foreground=COLORS["bg_dark"],
            **katana_slash
        ),
        widget.GroupBox2(
            background=COLORS["panel_dark"],
            font="JetBrains Mono, sans-serif",
            fontsize=12,
            margin_x=2,
            margin_y=3,
            padding_x=7,
            rules=build_resistor_groupbox_rules(),
            **katana_slash
        ),
        widget.WindowName(
            background=COLORS["panel_mid"],
            foreground=COLORS["text_white"],
            max_chars=40,
        ),
        widget.Spacer(
            background=COLORS["panel_mid"],
            **katana_slash
        ),
        widget.Net(
            font="Sans",
            format="🌐 ⬇️{down:6.2f} ⬆️{up:6.2f}",
            background=COLORS["accent_red"],
            foreground=COLORS["text_white"],
            **katana_slash
        ),
        widget.CPU(
            font="Sans",
            format="💻 {load_percent}%",
            background=COLORS["panel_dark"],
            foreground=COLORS["text_white"],
            mouse_callbacks={
                'Button1': lazy.spawn(SYSINFO)
            },
            **katana_slash
        ),
        widget.ThermalSensor(
            font="Sans",
            format="🔥 {temp}°C",
            background=COLORS["accent_red"],
            foreground=COLORS["text_white"],
            foreground_alert=COLORS["accent_red"],
            threshold=75,
            **katana_slash
        ),
        widget.Memory(
            font="Sans",
            format="🧠 {MemUsed:.0f}{mm}",
            measure_mem='M',
            background=COLORS["panel_dark"],
            foreground=COLORS["text_white"],
            mouse_callbacks={
                'Button1': lazy.spawn(HTOP),
            },
            **katana_slash
        ),
        widget.Volume(
            font="Sans",
            fmt="🔊 {}",
            background=COLORS["accent_red"],
            foreground=COLORS["text_white"],
            mouse_callbacks={
                'Button1': lazy.spawn(f"{SOUND} mixer"),
                'Button3': lazy.spawn(f"{SOUND} mute")
            },
            **katana_slash
        ),
    ]

    # Only include Battery widget on systems that actually have a battery (laptops)
    # Prevents errors/blank widgets on Desktop systems and DietPi SBCs
    has_battery = bool(glob.glob("/sys/class/power_supply/BAT*"))
    if has_battery:
        widgets_list.append(
            widget.Battery(
                font="Sans",
                format="{char} {percent:2.0%}",
                charge_char="⚡",
                discharge_char="🔋",
                full_char="🔋",
                empty_char="🪫",
                unknown_char="🔌",
                low_percentage=0.2,
                low_foreground=COLORS["panel_dark"],
                foreground=COLORS["text_white"],
                update_interval=10,
                **katana_slash
            )
        )

    widgets_list.extend([
        widget.Clock(
            format="%Y-%m-%d %H:%M",
            background=COLORS["accent_red"],
            foreground=COLORS["text_white"],
            padding=10,
            **katana_slash
        ),
        widget.Chord(
            name_transform=lambda name: name.upper(),
        ),
        widget.Systray(
            padding=5,
            **katana_slash
        ),
        widget.TextBox(
            font="Sans",
            text="⏻",
            background=COLORS["accent_red"],
            foreground=COLORS["text_white"],
            padding=10,
            mouse_callbacks={
                'Button1': lazy.spawn(POWER)
            }
        ),
    ])

    return widgets_list


screens = [
    Screen(
        top=Bar(
            create_bar_widgets(),
            26,
            background=COLORS["bg_dark"],
            opacity=1.0,
            margin=[0, 0, 0, 0],
        ),
    ),
]

floating_layout = layout.Floating(
    border_focus=COLORS["accent_red"],
    border_normal=COLORS["panel_dark"],
    border_width=3,
    float_rules=[
        *layout.Floating.default_float_rules,
        Match(wm_class="confirmreset"),
        Match(wm_class="makebranch"),
        Match(wm_class="maketag"),
        Match(wm_class="ssh-askpass"),
        Match(title="branchdialog"),
        Match(title="pinentry"),
        Match(wm_class="scanner-float"),
    ]
)

mouse = [
    Drag([mod], "Button1", lazy.window.set_position_floating(), start=lazy.window.get_position()),
    Drag([mod], "Button3", lazy.window.set_size_floating(), start=lazy.window.get_size()),
    Click([mod], "Button2", lazy.window.bring_to_front()),
]

dgroups_key_binder = None
dgroups_app_rules: list = []
follow_mouse_focus = True
bring_front_click = False
floats_kept_above = True
cursor_warp = False
auto_fullscreen = True
focus_on_window_activation = "smart"
focus_previous_on_window_remove = False
reconfigure_screens = True
auto_minimize = True
wl_input_rules = None
wl_xcursor_theme = None
wl_xcursor_size = 24
wmname = "LG3D"

@hook.subscribe.startup_once
def autostart():
    home = os.path.expanduser('~/.config/qtile/bin/autostart.sh')
    if os.path.exists(home):
        subprocess.Popen([home])
