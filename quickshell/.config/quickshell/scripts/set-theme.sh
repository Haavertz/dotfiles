#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "$(realpath -- "$0")")/theme-state.sh"

theme="${1:-}"

if [[ -z "${theme}" ]]; then
    printf 'Usage: %s <theme|pywal>\n' "${0##*/}" >&2
    exit 2
fi

if [[ "${theme}" == "pywal" ]]; then
    wallpaper="$(current_wallpaper)"
    [[ -f "${wallpaper}" ]] || { printf 'Wallpaper not found: %s\n' "${wallpaper}" >&2; exit 1; }
    wal -n -q -i "${wallpaper}"
else
    theme_path="${themes_directory}/${theme}.json"
    [[ "${theme}" =~ ^[a-z0-9-]+$ && -f "${theme_path}" ]] || { printf 'Theme not found: %s\n' "${theme}" >&2; exit 2; }
    wal -n -q --theme "${theme_path}"
fi

mkdir -p -- "${state_directory}"
printf '%s\n' "${theme}" > "${theme_file}"
