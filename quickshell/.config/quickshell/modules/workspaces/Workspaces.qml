import Quickshell
import Quickshell.Hyprland
import QtQuick

import "../../services"
import "../../components"

Row {
   id: root

   spacing: 2

   Chip {
      icon: "󰣇"
      onClicked: Quickshell.execDetached(["vicinae", "toggle"])
   }

   Row {
      anchors.verticalCenter: parent.verticalCenter
      spacing: 0

      Repeater {
         model: ScriptModel {
            values: [...Hyprland.workspaces.values]
               .filter(workspace => workspace.id > 0)
               .sort((first, second) => first.id - second.id)
            objectProp: "id"
         }

         delegate: Item {
            id: button

            required property var modelData

            width: 24
            height: 28

            Text {
               anchors.centerIn: parent
               text: String.fromCodePoint(button.modelData.focused ? 0xF4BF : 0xF4C3)
               color: button.modelData.urgent
                     ? Colors.urgent
                     : button.modelData.focused ? Colors.foreground : Colors.muted
               font.family: "JetBrainsMono Nerd Font Mono"
               font.pixelSize: 13
               font.bold: true

               Behavior on color { ColorAnimation { duration: 180 } }
            }

            MouseArea {
               id: pointer
               anchors.fill: parent
               hoverEnabled: true
               cursorShape: Qt.PointingHandCursor
               onClicked: button.modelData.activate()
               onWheel: wheel => {
                  Hyprland.dispatch(wheel.angleDelta.y > 0 ? "workspace e-1" : "workspace e+1")
                  wheel.accepted = true
               }
            }
         }
      }
   }

   Text {
      anchors.verticalCenter: parent.verticalCenter
      leftPadding: 8
      text: "˹ハーヴェルツ˼"
      color: Qt.tint(Colors.foreground, Qt.rgba(Colors.background.r, Colors.background.g, Colors.background.b, 0.3))
      font.family: "Iosevka"
      font.pixelSize: 13
      font.bold: true
   }
}
