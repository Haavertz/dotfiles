import QtQuick

import "../../services"

Item {
   id: root

   required property string label
   required property bool active
   property var swatches: []
   property string hint: ""

   signal clicked()

   implicitWidth: 236
   implicitHeight: 32

   Rectangle {
      anchors.fill: parent
      radius: 4
      color: area.containsMouse ? Colors.surface : "transparent"
   }

   Text {
      id: check
      anchors.left: parent.left
      anchors.leftMargin: 8
      anchors.verticalCenter: parent.verticalCenter
      width: 14
      text: root.active ? String.fromCodePoint(0xF012C) : ""
      color: Colors.accent
      font.family: "JetBrainsMono Nerd Font Mono"
      font.pixelSize: 14
   }

   Text {
      anchors.left: check.right
      anchors.leftMargin: 8
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      color: root.active ? Colors.foreground : Colors.muted
      font.family: "Iosevka"
      font.pixelSize: 13
      font.bold: true
   }

   Row {
      anchors.right: parent.right
      anchors.rightMargin: 8
      anchors.verticalCenter: parent.verticalCenter
      spacing: 4

      Text {
         visible: root.hint !== ""
         anchors.verticalCenter: parent.verticalCenter
         text: root.hint
         color: Colors.faint
         font.family: "Iosevka"
         font.pixelSize: 12
      }

      Repeater {
         model: root.swatches

         Rectangle {
            required property color modelData
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 10
            radius: 5
            color: modelData
         }
      }
   }

   MouseArea {
      id: area
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.clicked()
   }
}
