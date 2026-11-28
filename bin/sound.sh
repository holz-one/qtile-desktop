#!/usr/bin/env bash
# Universal Audio & Volume Control Script
# Automatically detects and interfaces with:
# 1. PipeWire / WirePlumber (wpctl)
# 2. PulseAudio / PipeWire Pulse (pactl)
# 3. ALSA direct (amixer)
# Supports actions: up, down, mute, mic-mute, mixer, status

NOTIF_TAG="-h string:x-dunst-stack-tag:volume"

detect_backend() {
    if command -v wpctl &>/dev/null && wpctl status &>/dev/null; then
        echo "wpctl"
    elif command -v pactl &>/dev/null && pactl info &>/dev/null; then
        echo "pactl"
    elif command -v amixer &>/dev/null; then
        echo "amixer"
    else
        echo "none"
    fi
}

BACKEND=$(detect_backend)

get_volume_info() {
    local vol=0
    local state="UNMUTED"

    case "$BACKEND" in
        wpctl)
            local output
            output=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
            local vol_raw
            vol_raw=$(echo "$output" | awk '{print $2}')
            vol=$(awk -v v="${vol_raw:-0}" 'BEGIN { printf "%.0f", v * 100 }')
            if echo "$output" | grep -q "MUTED"; then
                state="MUTED"
            fi
            ;;
        pactl)
            vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | head -n 1 | grep -o '[0-9]*%' | head -n 1 | tr -d '%')
            if pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -q "yes"; then
                state="MUTED"
            fi
            ;;
        amixer)
            local output
            output=$(amixer get Master 2>/dev/null)
            vol=$(echo "$output" | grep -o "[0-9]*%" | head -n 1 | tr -d '%')
            if echo "$output" | grep -q "\[off\]"; then
                state="MUTED"
            fi
            ;;
        *)
            vol=0
            state="UNMUTED"
            ;;
    esac

    echo "${state} ${vol:-0}"
}

send_notification() {
    command -v notify-send &>/dev/null || return 0
    local state="$1"
    local vol="$2"

    if [ "$state" = "MUTED" ]; then
        notify-send $NOTIF_TAG "Audio Muted" "Volume: [${vol}%]" -i audio-volume-muted -h int:value:0
    elif [ "$vol" -eq 0 ]; then
        notify-send $NOTIF_TAG "Volume" "0%" -i audio-volume-low -h int:value:0
    elif [ "$vol" -lt 50 ]; then
        notify-send $NOTIF_TAG "Volume" "${vol}%" -i audio-volume-low -h int:value:"$vol"
    else
        notify-send $NOTIF_TAG "Volume" "${vol}%" -i audio-volume-high -h int:value:"$vol"
    fi
}

case "$1" in
    up)
        case "$BACKEND" in
            wpctl)  wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ -l 1.0 ;;
            pactl)  pactl set-sink-volume @DEFAULT_SINK@ +5% ;;
            amixer) amixer -q sset Master 5%+ ;;
        esac
        read -r state vol <<< "$(get_volume_info)"
        send_notification "$state" "$vol"
        ;;

    down)
        case "$BACKEND" in
            wpctl)  wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
            pactl)  pactl set-sink-volume @DEFAULT_SINK@ -5% ;;
            amixer) amixer -q sset Master 5%- ;;
        esac
        read -r state vol <<< "$(get_volume_info)"
        send_notification "$state" "$vol"
        ;;

    mute)
        case "$BACKEND" in
            wpctl)  wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
            pactl)  pactl set-sink-mute @DEFAULT_SINK@ toggle ;;
            amixer) amixer -q sset Master toggle ;;
        esac
        read -r state vol <<< "$(get_volume_info)"
        send_notification "$state" "$vol"
        ;;

    mic-mute)
        local mic_state="ACTIVE"
        case "$BACKEND" in
            wpctl)
                wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
                if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q "MUTED"; then
                    mic_state="MUTED"
                fi
                ;;
            pactl)
                pactl set-source-mute @DEFAULT_SOURCE@ toggle
                if pactl get-source-mute @DEFAULT_SOURCE@ 2>/dev/null | grep -q "yes"; then
                    mic_state="MUTED"
                fi
                ;;
            amixer)
                amixer -q sset Capture toggle 2>/dev/null || amixer -q sset Mic toggle 2>/dev/null
                if amixer get Capture 2>/dev/null | grep -q "\[off\]"; then
                    mic_state="MUTED"
                fi
                ;;
        esac

        if command -v notify-send &>/dev/null; then
            if [ "$mic_state" = "MUTED" ]; then
                notify-send $NOTIF_TAG "Microphone Muted" "Input Disabled" -i microphone-sensitivity-muted
            else
                notify-send $NOTIF_TAG "Microphone Unmuted" "Input Active" -i audio-input-microphone
            fi
        fi
        ;;

    mixer)
        if command -v pavucontrol &>/dev/null; then
            nohup pavucontrol >/dev/null 2>&1 &
        elif command -v pavucontrol-qt &>/dev/null; then
            nohup pavucontrol-qt >/dev/null 2>&1 &
        elif command -v alsamixer &>/dev/null; then
            TERM_EMU="${TERMINAL:-kitty}"
            exec "$TERM_EMU" -T "Volume Control" -e alsamixer
        else
            notify-send "Audio Mixer" "No mixer application found (install pavucontrol or alsa-utils)." 2>/dev/null || true
        fi
        ;;

    status)
        get_volume_info
        ;;

    *)
        echo "Usage: $0 {up|down|mute|mic-mute|mixer|status}"
        exit 1
        ;;
esac
