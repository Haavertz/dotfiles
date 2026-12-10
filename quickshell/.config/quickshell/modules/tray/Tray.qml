import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

import "../../services"

Row {
   id: root

   required property var window
   readonly property var hidden: ["vicinae"]

   spacing: 2
   visible: items.count > 0

   Repeater {
      id: items
      model: SystemTray.items.values.filter(item => !root.hidden.includes(item.id))

      delegate: Item {
         id: entry

         required property var modelData

         width: 28
         height: 28


         IconImage {
            anchors.centerIn: parent
            implicitSize: 15
            source: entry.modelData.icon
         }

         MouseArea {
            id: pointer
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
               const item = entry.modelData
               if (mouse.button === Qt.MiddleButton) {
                  item.secondaryActivate()
               } else if (mouse.button === Qt.RightButton || item.onlyMenu) {
                  if (!item.hasMenu) return
                  const point = entry.mapToItem(null, 0, entry.height)
                  item.display(root.window, point.x, point.y)
               } else {
                  item.activate()
               }
            }
            onWheel: wheel => entry.modelData.scroll(wheel.angleDelta.y, false)
         }
      }
   }
}
