//@ pragma UseQApplication

import Quickshell
import Quickshell.Io
import QtQuick

import "services"
import "modules/bar"
import "modules/wallpaper"

ShellRoot {
   IpcHandler {
      target: "wallpaper"

      function open(): void { Appearance.wallpaperPanelVisible = true }
      function close(): void { Appearance.wallpaperPanelVisible = false }
      function toggle(): void { Appearance.wallpaperPanelVisible = !Appearance.wallpaperPanelVisible }
      function status(): bool { return Appearance.wallpaperPanelVisible }
   }

   IpcHandler {
      target: "theme"

      function set(name: string): void { Appearance.setTheme(name) }
      function current(): string { return Appearance.theme }
      function toggle(): void { Appearance.themePopupVisible = !Appearance.themePopupVisible }
   }

   Variants {
      model: Quickshell.screens.length > 0 ? [Quickshell.screens[0]] : []

      delegate: Component {
         Scope {
            id: screenScope

            required property var modelData

            Bar {
               screen: screenScope.modelData
            }

            WallpaperPanel {
               screen: screenScope.modelData
            }
         }
      }
   }
}
