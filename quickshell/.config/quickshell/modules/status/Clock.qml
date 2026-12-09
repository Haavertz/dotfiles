import Quickshell
import QtQuick

import "../../components"

Chip {
   id: root

   property bool popupHovered: false

   label: Qt.formatDateTime(clock.date, "HH:mm")

   onHoveredChanged: closeDelay.restart()
   onPopupHoveredChanged: closeDelay.restart()

   SystemClock {
      id: clock
      precision: SystemClock.Minutes
   }

   Timer {
      id: closeDelay
      interval: 120
      onTriggered: popup.visible = root.hovered || root.popupHovered
   }

   CalendarPopup {
      id: popup
      anchor.item: root
      anchor.rect.x: (root.width - implicitWidth) / 2
      anchor.rect.y: root.height + 4
      today: clock.date
      onHoveredChanged: root.popupHovered = hovered
   }
}
