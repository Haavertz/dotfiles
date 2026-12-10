<h1 align="center">dotfiles</h1>

<p align="center">
  Arch Linux with Hyprland.
</p>

<p align="center">
  <img src="./assets/desktop.webp" alt="Hyprland desktop with the Quickshell bar, the wallpaper picker and fastfetch in kitty">
</p>

## What is inside

- **hypr**: Hyprland (Lua config), hyprlock, hypridle and hyprpaper
- **quickshell**: top bar, wallpaper picker, themes and network popup
- **wal**: pywal template for the hyprlock colors
- **kitty**, **zsh**, **starship** and **fastfetch**
- **vicinae**: launcher
- **scripts** and **wallpapers**

## Install

Each folder is a [GNU Stow](https://www.gnu.org/software/stow/) package:

```sh
git clone https://github.com/Haavertz/dotfiles ~/documents/github/dotfiles
cd ~/documents/github/dotfiles
stow hypr quickshell kitty zsh
```
