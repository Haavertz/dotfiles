import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

import "../../services"

Item {
   id: root

   readonly property var device: Networking.devices.values.find(d => d.connected) ?? null
   readonly property bool online: device !== null
   readonly property bool wifi: device?.type === DeviceType.Wifi
   readonly property real strength: wifi ? (device.networks.values.find(n => n.connected)?.signalStrength ?? 0) : 0

   readonly property int glyph: !online ? 0xF092F
      : !wifi ? 0xF0200
      : strength > 0.75 ? 0xF0928
      : strength > 0.5 ? 0xF0925
      : strength > 0.25 ? 0xF0922
      : 0xF091F

   implicitWidth: 28
   implicitHeight: 28


   Text {
      id: icon
      anchors.centerIn: parent
      text: String.fromCodePoint(root.glyph)
      color: root.online ? Colors.foreground : Colors.muted
      font.family: "JetBrainsMono Nerd Font Mono"
      font.pixelSize: 15
   }

   Text {
      visible: !root.online
      anchors.right: icon.right
      anchors.bottom: icon.bottom
      anchors.rightMargin: -3
      anchors.bottomMargin: -1
      text: String.fromCodePoint(0xF0156)
      color: Colors.urgent
      font.family: "JetBrainsMono Nerd Font Mono"
      font.pixelSize: 9
      font.bold: true
   }

   MouseArea {
      id: pointer
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: popup.visible = !popup.visible
      onContainsMouseChanged: closeDelay.restart()
   }

   Timer {
      id: closeDelay
      interval: 300
      onTriggered: if (!pointer.containsMouse && !popup.hovered && !popup.typing) popup.visible = false
   }

   NetworkPopup {
      id: popup
      screen: root.QsWindow.window?.screen ?? null
      visible: false
      onHoveredChanged: closeDelay.restart()
   }

   IpcHandler {
      target: "network"

      function toggle(): void { popup.visible = !popup.visible }
      function open(): void { popup.visible = true }
      function close(): void { popup.visible = false }
   }
}
