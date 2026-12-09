state_directory="${XDG_CACHE_HOME:-${HOME}/.cache}/quickshell"
theme_file="${state_directory}/theme"
themes_directory="$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")/../themes"

current_theme() {
    if [[ -s "${theme_file}" ]]; then
        cat -- "${theme_file}"
    else
        printf 'pywal\n'
    fi
}

current_wallpaper() {
    sed -n -E 's/^[[:space:]]*path = (.*)$/\1/p' "${HOME}/.config/hypr/hyprpaper.conf" | head -n 1
}
