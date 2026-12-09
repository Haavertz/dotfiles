import Quickshell
import QtQuick

import "../../services"
import "../workspaces"
import "../media"
import "../tray"
import "../status"
import "../wallpaper"
import "../theme"

PanelWindow {
   id: bar

   anchors { top: true; left: true; right: true }
   implicitHeight: 30
   color: Colors.background

   Workspaces {
      anchors.left: parent.left
      anchors.leftMargin: 6
      anchors.verticalCenter: parent.verticalCenter
   }

   Clock {
      anchors.centerIn: parent
   }

   Row {
      anchors.right: parent.right
      anchors.rightMargin: 6
      anchors.verticalCenter: parent.verticalCenter
      spacing: 12

      Tray { window: bar; anchors.verticalCenter: parent.verticalCenter }

      Row {
         spacing: 2
         WallpaperButton {}
         ThemeButton {}
         Media {}
         Network {}
      }
   }
}
