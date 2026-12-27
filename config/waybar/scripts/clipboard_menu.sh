#!/usr/bin/env bash
choice=$(cliphist list | wofi --dmenu --width 700 --height 400) || exit 0
[[ -n $choice ]] && printf '%s\n' "$choice" | cliphist decode | wl-copy
