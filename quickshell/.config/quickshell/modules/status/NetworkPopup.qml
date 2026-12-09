import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Wayland
import QtQuick

import "../../services"

PanelWindow {
   id: root

   readonly property alias hovered: hover.hovered
   readonly property bool typing: expandedName !== ""
   property string expandedName: ""
   property string failedName: ""
   property var addresses: ({})

   readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
   readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
   readonly property var networks: {
      if (!wifi || !Networking.wifiEnabled)
         return []
      return wifi.networks.values
         .filter(n => n.name !== "")
         .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
   }

   function isSecured(network) {
      return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe
   }

   function choose(network) {
      failedName = ""
      if (network.connected) {
         network.disconnect()
         expandedName = ""
      } else if (network.known || !isSecured(network)) {
         network.connect()
         expandedName = ""
      } else {
         expandedName = expandedName === network.name ? "" : network.name
      }
   }

   function readAddresses() {
      const names = [wired?.name, wifi?.name].filter(n => n)
      if (names.length === 0)
         return
      addressReader.command = ["sh", "-c", names.map(n => `printf '%s ' ${n}; nmcli -g IP4.ADDRESS device show ${n} | head -1`).join("; ")]
      addressReader.running = true
   }

   anchors { top: true; right: true }
   margins { top: 4; right: 6 }
   implicitWidth: 300
   implicitHeight: content.implicitHeight + 16
   exclusionMode: ExclusionMode.Normal
   exclusiveZone: 0
   color: "transparent"
   WlrLayershell.layer: WlrLayer.Overlay
   WlrLayershell.keyboardFocus: typing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

   onVisibleChanged: {
      expandedName = ""
      failedName = ""
      if (wifi)
         wifi.scannerEnabled = visible
      if (visible)
         readAddresses()
   }

   Process {
      id: addressReader
      stdout: StdioCollector {
         onStreamFinished: {
            const result = {}
            for (const line of text.trim().split("\n")) {
               const [device, address] = line.trim().split(" ")
               if (device && address)
                  result[device] = address.replace(/\/\d+$/, "")
            }
            root.addresses = result
         }
      }
   }

   Process {
      id: rescan
      command: ["nmcli", "device", "wifi", "rescan"]
   }

   Connections {
      target: root.wifi
      enabled: root.wifi !== null
      function onConnectedChanged() { root.readAddresses() }
   }

   Rectangle {
      anchors.fill: parent
      radius: 6
      color: Colors.background
      border.width: 1
      border.color: Colors.surface

      HoverHandler { id: hover }

      Column {
         id: content
         anchors.top: parent.top
         anchors.topMargin: 8
         anchors.horizontalCenter: parent.horizontalCenter
         width: 284
         spacing: 2

         Item {
            width: parent.width
            height: 26

            Text {
               anchors.left: parent.left
               anchors.leftMargin: 8
               anchors.verticalCenter: parent.verticalCenter
               text: "redes"
               color: Colors.muted
               font.family: "Iosevka"
               font.pixelSize: 13
               font.bold: true
            }

            Row {
               anchors.right: parent.right
               anchors.rightMargin: 6
               anchors.verticalCenter: parent.verticalCenter
               spacing: 4
               visible: root.wifi !== null

               Text {
                  width: 24
                  horizontalAlignment: Text.AlignHCenter
                  anchors.verticalCenter: parent.verticalCenter
                  visible: Networking.wifiEnabled
                  text: String.fromCodePoint(0xF0450)
                  color: refreshArea.containsMouse ? Colors.foreground : Colors.muted
                  font.family: "JetBrainsMono Nerd Font Mono"
                  font.pixelSize: 14

                  MouseArea {
                     id: refreshArea
                     anchors.fill: parent
                     hoverEnabled: true
                     cursorShape: Qt.PointingHandCursor
                     onClicked: rescan.running = true
                  }
               }

               Text {
                  width: 28
                  horizontalAlignment: Text.AlignHCenter
                  anchors.verticalCenter: parent.verticalCenter
                  text: String.fromCodePoint(Networking.wifiEnabled ? 0xF0521 : 0xF0A19)
                  color: Networking.wifiEnabled ? Colors.accent : Colors.muted
                  font.family: "JetBrainsMono Nerd Font Mono"
                  font.pixelSize: 20

                  MouseArea {
                     anchors.fill: parent
                     cursorShape: Qt.PointingHandCursor
                     onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                  }
               }
            }
         }

         Item {
            visible: root.wired !== null
            width: parent.width
            height: 32

            Text {
               id: wiredDot
               anchors.left: parent.left
               anchors.leftMargin: 8
               anchors.verticalCenter: parent.verticalCenter
               width: 14
               text: root.wired?.connected ? "●" : "○"
               color: root.wired?.connected ? Colors.accent : Colors.faint
               font.family: "Iosevka"
               font.pixelSize: 12
            }

            Column {
               anchors.left: wiredDot.right
               anchors.leftMargin: 6
               anchors.verticalCenter: parent.verticalCenter

               Text {
                  text: "cabo"
                  color: root.wired?.connected ? Colors.foreground : Colors.muted
                  font.family: "Iosevka"
                  font.pixelSize: 13
                  font.bold: true
               }

               Text {
                  text: !root.wired?.hasLink ? "desconectado"
                     : [root.wired.name, root.addresses[root.wired.name]].filter(s => s).join(" · ")
                  color: Colors.faint
                  font.family: "Iosevka"
                  font.pixelSize: 11
               }
            }

            Row {
               anchors.right: parent.right
               anchors.rightMargin: 8
               anchors.verticalCenter: parent.verticalCenter
               spacing: 8

               Text {
                  visible: (root.wired?.linkSpeed ?? 0) > 0
                  anchors.verticalCenter: parent.verticalCenter
                  text: root.wired?.linkSpeed >= 1000 ? (root.wired.linkSpeed / 1000) + " Gb" : (root.wired?.linkSpeed ?? 0) + " Mb"
                  color: Colors.faint
                  font.family: "Iosevka"
                  font.pixelSize: 11
               }

               Text {
                  anchors.verticalCenter: parent.verticalCenter
                  text: String.fromCodePoint(0xF0200)
                  color: root.wired?.connected ? Colors.foreground : Colors.muted
                  font.family: "JetBrainsMono Nerd Font Mono"
                  font.pixelSize: 15
               }
            }
         }

         Rectangle {
            visible: root.wired !== null
            width: parent.width
            height: 1
            color: Colors.surface
         }

         Text {
            visible: root.networks.length === 0
            leftPadding: 8
            topPadding: 6
            bottomPadding: 6
            text: !root.wifi ? "sem adaptador wi-fi"
               : !Networking.wifiEnabled ? "wi-fi desligado"
               : "procurando redes…"
            color: Colors.faint
            font.family: "Iosevka"
            font.pixelSize: 12
         }

         Repeater {
            model: root.networks

            WifiRow {
               required property var modelData

               width: parent.width
               name: modelData.name
               strength: modelData.signalStrength
               secured: root.isSecured(modelData)
               connected: modelData.connected
               busy: modelData.stateChanging
               expanded: root.expandedName === modelData.name
               failed: root.failedName === modelData.name
               address: root.addresses[root.wifi?.name] ?? ""

               onClicked: root.choose(modelData)
               onSubmitted: psk => {
                  root.failedName = ""
                  modelData.connectWithPsk(psk)
                  root.expandedName = ""
               }
               onCancelled: root.expandedName = ""

               Connections {
                  target: modelData
                  function onConnectionFailed(reason) {
                     root.failedName = modelData.name
                     root.expandedName = modelData.name
                  }
               }
            }
         }
      }
   }
}
