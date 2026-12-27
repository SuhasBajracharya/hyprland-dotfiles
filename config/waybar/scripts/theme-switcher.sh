#!/usr/bin/env bash
set -eu
dir="$HOME/.config/hypr/wallpapers"
shopt -s nullglob nocaseglob
images=("$dir"/*.{jpg,jpeg,png})
count=${#images[@]}
((count)) || { notify-send "No wallpapers in $dir"; exit 1; }
case ${1:-next} in
    list)
        choice=$(printf '%s\n' "${images[@]##*/}" | wofi -d -p Wallpaper -Dcolumns=1) || exit 0
        index=-1
        for i in "${!images[@]}"; do
            if [[ ${images[i]##*/} == "$choice" ]]; then index=$i; break; fi
        done
        (( index >= 0 )) || exit 0 ;;
    random) index=$((RANDOM % count)) ;;
    next)
        active=$(hyprctl hyprpaper listactive)
        index=0
        for i in "${!images[@]}"; do
            if [[ $active == *": ${images[i]}"* ]]; then
                index=$(((i + 1) % count))
                break
            fi
        done ;;
    *) exit 2 ;;
esac
hyprctl hyprpaper wallpaper ",${images[index]},cover"
