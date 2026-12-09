#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "$(realpath -- "$0")")/theme-state.sh"

selected="${1:-}"
wallpaper_directory="$(realpath -e -- "${HOME}/wallpapers")"
hyprpaper_config="${HOME}/.config/hypr/hyprpaper.conf"
hyprlock_config="${HOME}/.config/hypr/hyprlock.conf"
hyprlock_background="${XDG_CACHE_HOME:-${HOME}/.cache}/hyprlock-bg.jpg"

if [[ -z "${selected}" ]]; then
    printf 'Usage: %s <wallpaper>\n' "${0##*/}" >&2
    exit 2
fi

[[ "${selected}" == /* ]] || selected="${wallpaper_directory}/${selected}"
wallpaper="$(realpath -e -- "${selected}")"

if [[ "${wallpaper}" != "${wallpaper_directory}"/* ]]; then
    printf 'Wallpaper outside %s: %s\n' "${wallpaper_directory}" "${wallpaper}" >&2
    exit 2
fi

escape_sed() {
    local value="${1//\\/\\\\}"
    value="${value//&/\\&}"
    printf '%s' "${value//|/\\|}"
}

wallpaper_sed="$(escape_sed "${wallpaper}")"
sed -i '/^preload =/d' "${hyprpaper_config}"
sed -i "1i preload = ${wallpaper_sed}" "${hyprpaper_config}"
sed -i -E "s|^([[:space:]]*)path = .*|\\1path = ${wallpaper_sed}|" "${hyprpaper_config}"

if ! hyprctl hyprpaper wallpaper ",${wallpaper},cover" >/dev/null 2>&1; then
    pkill -x hyprpaper 2>/dev/null || true
    setsid -f hyprpaper >/dev/null 2>&1
fi

# Hyprlock decodes a 5K JPEG slowly. Give it a copy at the monitor size.
lock_size="$(hyprctl monitors -j 2>/dev/null | jq -r 'max_by(.width * .height) | "\(.width)x\(.height)"' 2>/dev/null || true)"
[[ "${lock_size}" =~ ^[0-9]+x[0-9]+$ ]] || lock_size="2560x1080"
mkdir -p -- "${hyprlock_background%/*}"
lock_path="${wallpaper}"
if magick "${wallpaper}[0]" -resize "${lock_size}^" -gravity center -extent "${lock_size}" -quality 92 "${hyprlock_background%.jpg}.tmp.jpg" 2>/dev/null; then
    mv -f -- "${hyprlock_background%.jpg}.tmp.jpg" "${hyprlock_background}"
    lock_path="${hyprlock_background}"
else
    rm -f -- "${hyprlock_background%.jpg}.tmp.jpg"
fi
sed -i -E "s|^([[:space:]]*)path = .*|\\1path = $(escape_sed "${lock_path}")|" "${hyprlock_config}"

if [[ "$(current_theme)" == "pywal" ]]; then
    wal -n -q -i "${wallpaper}"
fi
