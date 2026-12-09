import Quickshell
import Quickshell.Widgets
import QtQuick

import "../../services"

PopupWindow {
   id: root

   property var player: null
   readonly property alias hovered: hover.hovered

   implicitWidth: 260
   implicitHeight: 72
   visible: false
   color: "transparent"

   component Control: Text {
      id: control

      signal clicked()

      color: area.containsMouse ? Colors.accent : Colors.foreground
      opacity: enabled ? 1 : 0.35
      font.family: "JetBrainsMono Nerd Font Mono"
      font.pixelSize: 14

      MouseArea {
         id: area
         anchors.fill: parent
         anchors.margins: -4
         hoverEnabled: true
         cursorShape: Qt.PointingHandCursor
         onClicked: control.clicked()
      }
   }

   Rectangle {
      anchors.fill: parent
      radius: 6
      color: Colors.background
      border.width: 1
      border.color: Colors.surface

      HoverHandler { id: hover }

      ClippingRectangle {
         id: art
         anchors.left: parent.left
         anchors.leftMargin: 12
         anchors.verticalCenter: parent.verticalCenter
         width: 48
         height: 48
         radius: 4
         color: Colors.surface

         Image {
            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectCrop
         }

         Text {
            anchors.centerIn: parent
            visible: !(root.player?.trackArtUrl)
            text: String.fromCodePoint(0xF075A)
            color: Colors.muted
            font.family: "JetBrainsMono Nerd Font Mono"
            font.pixelSize: 20
         }
      }

      Column {
         anchors.left: art.right
         anchors.leftMargin: 10
         anchors.right: parent.right
         anchors.rightMargin: 12
         anchors.verticalCenter: parent.verticalCenter
         spacing: 2

         Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.player?.trackTitle || "Nothing playing"
            color: Colors.foreground
            font.family: "Iosevka"
            font.pixelSize: 13
            font.bold: true
         }

         Text {
            width: parent.width
            elide: Text.ElideRight
            visible: text !== ""
            text: root.player?.trackArtist ?? ""
            color: Colors.muted
            font.family: "Iosevka"
            font.pixelSize: 11
         }

         Row {
            topPadding: 4
            spacing: 16

            Control {
               text: String.fromCodePoint(0xF04AE)
               enabled: root.player?.canGoPrevious ?? false
               onClicked: root.player.previous()
            }

            Control {
               text: String.fromCodePoint(root.player?.isPlaying ? 0xF03E4 : 0xF040A)
               enabled: root.player?.canTogglePlaying ?? false
               onClicked: root.player.togglePlaying()
            }

            Control {
               text: String.fromCodePoint(0xF04AD)
               enabled: root.player?.canGoNext ?? false
               onClicked: root.player.next()
            }
         }
      }
   }
}
