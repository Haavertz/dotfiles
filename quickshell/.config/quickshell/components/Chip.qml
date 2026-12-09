import QtQuick

import "../services"

Item {
   id: root

   property string icon: ""
   property string label: ""
   property color iconColor: Colors.foreground
   property color labelColor: Colors.foreground
   property alias hovered: pointer.containsMouse

   signal clicked(var mouse)
   signal scrolled(var wheel)

   implicitWidth: label === "" ? 28 : row.implicitWidth + 12
   implicitHeight: 30


   Row {
      id: row
      anchors.centerIn: parent
      spacing: 6

      Text {
         visible: root.icon !== ""
         anchors.verticalCenter: parent.verticalCenter
         text: root.icon
         color: root.iconColor
         font.family: "JetBrainsMono Nerd Font Mono"
         font.pixelSize: 16
      }

      Text {
         visible: root.label !== ""
         anchors.verticalCenter: parent.verticalCenter
         text: root.label
         color: root.labelColor
         font.family: "Iosevka"
         font.pixelSize: 13
         font.bold: true
      }
   }

   MouseArea {
      id: pointer
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
      cursorShape: Qt.PointingHandCursor
      onClicked: mouse => root.clicked(mouse)
      onWheel: wheel => root.scrolled(wheel)
   }
}
