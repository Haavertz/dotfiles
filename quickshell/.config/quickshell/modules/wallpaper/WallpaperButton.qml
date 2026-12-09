import QtQuick

import "../../services"
import "../../components"

Chip {
   icon: String.fromCodePoint(0xF02E9)
   onClicked: Appearance.wallpaperPanelVisible = !Appearance.wallpaperPanelVisible
}
