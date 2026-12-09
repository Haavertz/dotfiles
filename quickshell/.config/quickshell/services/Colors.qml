pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
   readonly property var wal: JSON.parse(file.text())
   readonly property color background: wal.special.background
   readonly property color foreground: wal.special.foreground
   readonly property color accent: color(4)
   readonly property color urgent: color(1)
   readonly property color muted: Qt.tint(foreground, Qt.rgba(background.r, background.g, background.b, 0.5))
   readonly property color surface: Qt.tint(background, Qt.rgba(foreground.r, foreground.g, foreground.b, 0.06))
   readonly property color faint: Qt.tint(background, Qt.rgba(foreground.r, foreground.g, foreground.b, 0.25))

   function color(n) {
      return wal.colors["color" + n]
   }

   FileView {
      id: file
      path: Quickshell.env("HOME") + "/.cache/wal/colors.json"
      blockLoading: true
      watchChanges: true
      onFileChanged: reload()
   }
}
