import Quickshell.Services.Mpris
import QtQuick

import "../../services"
import "../../components"

Chip {
   id: root

   readonly property var players: Mpris.players.values
   readonly property var player: players.find(p => p.isPlaying) ?? players[0] ?? null
   property bool popupHovered: false

   icon: String.fromCodePoint(0xF075A)

   onClicked: popup.visible = !popup.visible
   onHoveredChanged: closeDelay.restart()
   onPopupHoveredChanged: closeDelay.restart()

   Timer {
      id: closeDelay
      interval: 300
      onTriggered: if (!root.hovered && !root.popupHovered) popup.visible = false
   }

   MediaPopup {
      id: popup
      anchor.item: root
      anchor.rect.x: (root.width - implicitWidth) / 2
      anchor.rect.y: root.height + 4
      player: root.player
      onHoveredChanged: root.popupHovered = hovered
   }
}
