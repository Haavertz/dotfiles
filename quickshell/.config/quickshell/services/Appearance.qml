pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
   id: root

   readonly property string theme: themeFile.text().trim() || "pywal"
   readonly property string wallpaper: {
      const match = hyprpaperFile.text().match(/^\s*path = (.+)$/m)
      return match ? match[1].trim() : ""
   }
   readonly property string themesDirectory: Quickshell.shellPath("themes")
   readonly property string wallpaperDirectory: Quickshell.env("HOME") + "/wallpapers"

   property bool wallpaperPanelVisible: false
   property bool themePopupVisible: false

   function setTheme(name) {
      runner.exec([Quickshell.shellPath("scripts/set-theme.sh"), name])
   }

   function setWallpaper(path) {
      runner.exec([Quickshell.shellPath("scripts/change-wallpaper.sh"), path])
   }

   Process {
      id: runner
      onExited: {
         themeFile.reload()
         hyprpaperFile.reload()
      }
   }

   FileView {
      id: themeFile
      path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/quickshell/theme"
      blockLoading: true
      printErrors: false
      watchChanges: true
      onFileChanged: reload()
   }

   FileView {
      id: hyprpaperFile
      path: Quickshell.env("HOME") + "/.config/hypr/hyprpaper.conf"
      blockLoading: true
      watchChanges: true
      onFileChanged: reload()
   }
}
