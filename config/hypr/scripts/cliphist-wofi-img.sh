#!/usr/bin/env bash
set -eu
umask 077
dir="${XDG_CACHE_HOME:-$HOME/.cache}/cliphist/thumbs"
mkdir -p "$dir"
entries=$(cliphist list)
[[ -n $entries ]] || exit 0

# Keep thumbnail paths independent of the clipboard text.
declare -A live=()
menu() {
    local id label file
    while IFS=$'\t' read -r id label; do
        [[ $id =~ ^[0-9]+$ ]] || continue
        if [[ $label =~ ^(\[\[)?[[:space:]]*binary.*(jpg|jpeg|png|bmp) ]]; then
            file="$dir/$id.png"
            live[$file]=1
            if [[ -s $file ]] || printf '%s\t\n' "$id" | cliphist decode | magick - -thumbnail '256x256>' "$file"; then
                printf 'img:%s\n' "$file"
                continue
            fi
        fi
        [[ $label == '<meta http-equiv='* ]] || printf '%s\t%s\n' "$id" "$label"
    done <<< "$entries"
    for file in "$dir"/*.png; do
        if [[ -f $file && ! -v live[$file] ]]; then rm -f -- "$file"; fi
    done
}
choice=$(menu | wofi -I --dmenu -p Clipboard --cache-file=/dev/null -Dcolumns=1 -Dimage_size=100 -Dynamic_lines=true) || exit 0
if [[ $choice == "img:$dir/"* ]]; then
    id=${choice##*/}
    id=${id%.png}
else
    id=${choice%%$'\t'*}
fi
[[ $id =~ ^[0-9]+$ ]] || exit 0
printf '%s\t\n' "$id" | cliphist decode | wl-copy
