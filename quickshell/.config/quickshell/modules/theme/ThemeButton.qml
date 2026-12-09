import QtQuick

import "../../services"
import "../../components"

Chip {
   id: root

   property bool popupHovered: false

   icon: String.fromCodePoint(0xF03D8)

   onClicked: Appearance.themePopupVisible = !Appearance.themePopupVisible
   onHoveredChanged: closeDelay.restart()
   onPopupHoveredChanged: closeDelay.restart()

   Timer {
      id: closeDelay
      interval: 300
      onTriggered: if (!root.hovered && !root.popupHovered) Appearance.themePopupVisible = false
   }

   ThemePopup {
      id: popup
      anchor.item: root
      anchor.rect.x: root.width - implicitWidth
      anchor.rect.y: root.height + 4
      visible: Appearance.themePopupVisible
      onHoveredChanged: root.popupHovered = hovered
   }
}
