#!/usr/bin/env bash
set -eu
case ${1:-menu} in
  menu)
    read -r w h < <(hyprctl -j monitors | jq -r '.[]|select(.focused)|[(.width/.scale|floor),(.height/.scale|floor)]|@tsv')
    x=$((w>980 ? (w-940)/2 : 18))
    y=$((h>300 ? (h-132)/2 : 18))
    exec "$HOME/.local/bin/wlogout" -n -b 5 -c 12 -L "$x" -R "$x" -T "$y" -B "$y" ;;
  suspend)
    hyprlock &
    # Wait for the compositor to confirm a session lock before suspending.
    for ((i=0;i<80;i++)); do
        if hyprctl -j locked | jq -e '.locked == true' >/dev/null; then
            exec systemctl suspend
        fi
        sleep .1
    done
    exit 1 ;;
  restart|poweroff|logout)
    choice=$(printf 'Cancel\nConfirm\n' | wofi -d -p "$1?" -W 360 -H 200 -Dcolumns=1 -Dsearch=) || exit 0
    [[ $choice == Confirm ]] || exit 0
    case $1 in
        restart) systemctl reboot ;;
        poweroff) systemctl poweroff ;;
        logout) hyprctl dispatch 'hl.dsp.exit()' ;;
    esac ;;
  *) exit 2 ;;
esac
