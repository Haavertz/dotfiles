import Quickshell
import QtQuick

import "../../services"

PopupWindow {
   id: root

   required property date today
   readonly property alias hovered: hover.hovered
   property int monthOffset: 0

   readonly property date shown: new Date(today.getFullYear(), today.getMonth() + monthOffset, 1)
   readonly property date gridStart: new Date(shown.getFullYear(), shown.getMonth(), 1 - shown.getDay())

   implicitWidth: content.implicitWidth + 24
   implicitHeight: content.implicitHeight + 24
   visible: false
   color: "transparent"

   onVisibleChanged: if (!visible) monthOffset = 0

   component Arrow: Text {
      id: arrow

      signal clicked()

      color: area.containsMouse ? Colors.accent : Colors.muted
      font.family: "Iosevka"
      font.pixelSize: 14
      font.bold: true

      MouseArea {
         id: area
         anchors.fill: parent
         anchors.margins: -5
         hoverEnabled: true
         cursorShape: Qt.PointingHandCursor
         onClicked: arrow.clicked()
      }
   }

   Rectangle {
      anchors.fill: parent
      radius: 6
      color: Colors.background
      border.width: 1
      border.color: Colors.surface

      HoverHandler { id: hover }

      WheelHandler {
         onWheel: event => root.monthOffset += event.angleDelta.y > 0 ? -1 : 1
      }

      Column {
         id: content
         anchors.centerIn: parent
         spacing: 6

         Item {
            width: grid.width
            height: title.implicitHeight

            Text {
               id: title
               anchors.left: parent.left
               anchors.leftMargin: 4
               text: root.shown.toLocaleDateString(Qt.locale("pt_BR"), "MMMM yyyy").toLowerCase()
               color: Colors.foreground
               font.family: "Iosevka"
               font.pixelSize: 12
               font.bold: true
            }

            Row {
               anchors.right: parent.right
               anchors.rightMargin: 4
               anchors.verticalCenter: title.verticalCenter
               spacing: 12

               Arrow { text: "‹"; onClicked: root.monthOffset-- }
               Arrow { text: "›"; onClicked: root.monthOffset++ }
            }
         }

         Grid {
            id: grid
            columns: 7
            spacing: 2

            Repeater {
               model: ["D", "S", "T", "Q", "Q", "S", "S"]

               delegate: Text {
                  required property string modelData
                  width: 22
                  horizontalAlignment: Text.AlignHCenter
                  text: modelData
                  color: Colors.muted
                  font.family: "Iosevka"
                  font.pixelSize: 10
                  font.bold: true
               }
            }

            Repeater {
               model: 42

               delegate: Item {
                  id: cell

                  required property int index
                  readonly property date day: new Date(root.gridStart.getFullYear(), root.gridStart.getMonth(), root.gridStart.getDate() + index)
                  readonly property bool inMonth: day.getMonth() === root.shown.getMonth()
                  readonly property bool isToday: day.toDateString() === root.today.toDateString()

                  width: 22
                  height: 22

                  Rectangle {
                     anchors.fill: parent
                     anchors.margins: 1
                     radius: 4
                     color: Colors.accent
                     visible: cell.isToday
                  }

                  Text {
                     anchors.centerIn: parent
                     text: cell.day.getDate()
                     color: cell.isToday ? Colors.background
                        : cell.inMonth ? Colors.foreground
                        : Colors.faint
                     font.family: "Iosevka"
                     font.pixelSize: 11
                     font.bold: cell.isToday
                  }
               }
            }
         }
      }
   }
}
