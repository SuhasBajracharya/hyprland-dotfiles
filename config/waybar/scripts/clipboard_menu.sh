#!/usr/bin/env bash
choice=$(cliphist list | wofi --dmenu -p Clipboard -Dcolumns=1 --width 700 --height 400) || exit 0
[[ -n $choice ]] && printf '%s\n' "$choice" | cliphist decode | wl-copy
