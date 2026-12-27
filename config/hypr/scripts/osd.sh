#!/usr/bin/env bash
set -eu
client=$(command -v swayosd-client || echo "$HOME/.local/bin/swayosd-client")
case "$1" in
    brighter|dimmer)
        step=5%+
        [[ $1 == dimmer ]] && step=5%-
        brightnessctl -q -e4 -n2 set "$step"
        percent=$(brightnessctl -m | cut -d, -f4 | tr -d %)
        "$client" --custom-icon display-brightness-symbolic --custom-progress "$(LC_ALL=C awk -v n="$percent" 'BEGIN{print n/100}')" --custom-progress-text "$percent%"
        ;;
    up) "$client" --max-volume 100 --output-volume +5 || wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
    down) "$client" --output-volume -5 || wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
    mute) "$client" --output-volume mute-toggle || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
    mic) "$client" --input-volume mute-toggle || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
esac
