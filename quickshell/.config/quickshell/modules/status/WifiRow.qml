import QtQuick

import "../../services"

Item {
   id: root

   required property string name
   required property real strength
   property bool secured: false
   property bool connected: false
   property bool busy: false
   property bool expanded: false
   property bool failed: false
   property string address: ""

   signal clicked()
   signal submitted(string psk)
   signal cancelled()

   readonly property int glyph: strength > 0.75 ? 0xF0928
      : strength > 0.5 ? 0xF0925
      : strength > 0.25 ? 0xF0922
      : 0xF091F

   implicitWidth: 280
   implicitHeight: line.height + (expanded ? password.height + 6 : 0)

   onExpandedChanged: {
      field.text = ""
      if (expanded)
         field.forceActiveFocus()
   }

   Item {
      id: line
      width: parent.width
      height: 32

      Rectangle {
         anchors.fill: parent
         radius: 4
         color: area.containsMouse || root.expanded ? Colors.surface : "transparent"
      }

      Text {
         id: dot
         anchors.left: parent.left
         anchors.leftMargin: 8
         anchors.verticalCenter: parent.verticalCenter
         width: 14
         text: root.connected ? "●" : "○"
         color: root.connected ? Colors.accent : Colors.faint
         font.family: "Iosevka"
         font.pixelSize: 12
      }

      Column {
         anchors.left: dot.right
         anchors.leftMargin: 6
         anchors.right: icons.left
         anchors.rightMargin: 8
         anchors.verticalCenter: parent.verticalCenter

         Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.name
            color: root.connected ? Colors.foreground : Colors.muted
            font.family: "Iosevka"
            font.pixelSize: 13
            font.bold: true
         }

         Text {
            visible: text !== ""
            text: root.busy ? "conectando…" : root.connected ? root.address : ""
            color: Colors.faint
            font.family: "Iosevka"
            font.pixelSize: 11
         }
      }

      Row {
         id: icons
         anchors.right: parent.right
         anchors.rightMargin: 8
         anchors.verticalCenter: parent.verticalCenter
         spacing: 8

         Text {
            visible: root.secured
            anchors.verticalCenter: parent.verticalCenter
            text: String.fromCodePoint(0xF033E)
            color: Colors.faint
            font.family: "JetBrainsMono Nerd Font Mono"
            font.pixelSize: 12
         }

         Text {
            anchors.verticalCenter: parent.verticalCenter
            text: String.fromCodePoint(root.glyph)
            color: root.connected ? Colors.accent : Colors.foreground
            font.family: "JetBrainsMono Nerd Font Mono"
            font.pixelSize: 18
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

   Item {
      id: password
      visible: root.expanded
      anchors.top: line.bottom
      anchors.topMargin: 6
      width: parent.width
      height: 28

      Rectangle {
         anchors.left: parent.left
         anchors.leftMargin: 28
         anchors.right: confirm.left
         anchors.rightMargin: 6
         height: parent.height
         radius: 4
         color: "transparent"
         border.width: 1
         border.color: root.failed ? Colors.urgent : Colors.faint

         TextInput {
            id: field
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            passwordCharacter: "•"
            color: Colors.foreground
            font.family: "Iosevka"
            font.pixelSize: 13
            font.letterSpacing: 2
            clip: true
            Keys.onReturnPressed: if (text !== "") root.submitted(text)
            Keys.onEnterPressed: if (text !== "") root.submitted(text)
            Keys.onEscapePressed: root.cancelled()
         }

         Text {
            visible: field.text === ""
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.failed ? "senha incorreta" : "senha"
            color: root.failed ? Colors.urgent : Colors.faint
            font.family: "Iosevka"
            font.pixelSize: 12
         }
      }

      Rectangle {
         id: confirm
         anchors.right: parent.right
         anchors.rightMargin: 8
         anchors.verticalCenter: parent.verticalCenter
         height: parent.height
         width: height
         radius: 4
         color: confirmArea.containsMouse ? Colors.accent : Colors.surface

         Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(0xF005C)
            color: confirmArea.containsMouse ? Colors.background : Colors.foreground
            font.family: "JetBrainsMono Nerd Font Mono"
            font.pixelSize: 12
         }

         MouseArea {
            id: confirmArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (field.text !== "") root.submitted(field.text)
         }
      }
   }
}
