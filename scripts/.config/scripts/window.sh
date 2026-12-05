#!/bin/bash
# fuzzel window switcher with app icons (was: rofi -show window)

APPDIRS=(/usr/share/applications ~/.local/share/applications
         /var/lib/flatpak/exports/share/applications
         ~/.local/share/flatpak/exports/share/applications)

# window class -> icon name, via the app's .desktop file
icon_for() {
    local class=$1 f
    for d in "${APPDIRS[@]}"; do
        f=$(find "$d" -maxdepth 1 -iname "$class.desktop" 2>/dev/null | head -1)
        [ -n "$f" ] && break
    done
    [ -z "$f" ] && f=$(grep -lisx "StartupWMClass=$class" "${APPDIRS[@]/%//*.desktop}" 2>/dev/null | head -1)
    local icon
    [ -n "$f" ] && icon=$(grep -m1 '^Icon=' "$f" | cut -d= -f2-)
    echo "${icon:-${class,,}}"
}

mapfile -t rows < <(hyprctl clients -j | jq -r '
    .[] | select(.mapped and .workspace.id != -1 and .title != "")
    | [.address, .class, .workspace.name, .title] | @tsv')
[ ${#rows[@]} -eq 0 ] && exit 0

# print the menu; icon tags use NUL, so this must be piped, not stored
list() {
    declare -A icons
    for r in "${rows[@]}"; do
        IFS=$'\t' read -r addr class ws title <<<"$r"
        [ -z "${icons[$class]+x}" ] && icons[$class]=$(icon_for "$class")
        printf '[%s]  %s  —  %s\0icon\x1f%s\n' "$ws" "$class" "$title" "${icons[$class]}"
    done
}

idx=$(list | fuzzel --dmenu --index --prompt "window  " --lines 12 --width 70)
[[ "$idx" =~ ^[0-9]+$ ]] || exit 0
addr=$(cut -f1 <<<"${rows[$idx]}")
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
