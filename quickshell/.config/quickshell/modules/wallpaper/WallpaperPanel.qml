import Quickshell
import Quickshell.Wayland
import Qt.labs.folderlistmodel
import QtQuick

import "../../services"

PanelWindow {
   id: root

   property var files: []

   function baseName(fileName) {
      return fileName.replace(/\.[^.]+$/, "")
   }

   function readFiles() {
      const result = []
      for (let i = 0; i < folder.count; i++) {
         const name = folder.get(i, "fileName")
         if (!name.startsWith("preview-"))
            result.push(name)
      }
      files = result
      const active = files.findIndex(name => Appearance.wallpaper.endsWith("/" + name))
      list.currentIndex = Math.max(0, active)
      list.positionViewAtIndex(list.currentIndex, ListView.Center)
   }

   function choose(index) {
      if (index < 0 || index >= files.length)
         return
      Appearance.setWallpaper(Appearance.wallpaperDirectory + "/" + files[index])
      Appearance.wallpaperPanelVisible = false
   }

   visible: Appearance.wallpaperPanelVisible
   anchors { top: true; bottom: true; left: true }
   margins { top: 8; bottom: 8; left: 8 }
   implicitWidth: 320
   exclusionMode: ExclusionMode.Normal
   exclusiveZone: 0
   color: "transparent"
   WlrLayershell.layer: WlrLayer.Overlay
   WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

   onVisibleChanged: {
      if (!visible)
         return
      folder.folder = ""
      folder.folder = "file://" + Appearance.wallpaperDirectory
      list.forceActiveFocus()
   }

   FolderListModel {
      id: folder
      folder: "file://" + Appearance.wallpaperDirectory
      nameFilters: ["*.jpg", "*.JPG", "*.jpeg", "*.JPEG", "*.png", "*.PNG", "*.webp", "*.WEBP"]
      showDirs: false
      sortField: FolderListModel.Name
      onStatusChanged: if (status === FolderListModel.Ready) root.readFiles()
   }

   Rectangle {
      anchors.fill: parent
      radius: 6
      color: Colors.background
      border.width: 1
      border.color: Colors.surface

      Text {
         id: title
         anchors.left: parent.left
         anchors.top: parent.top
         anchors.margins: 12
         text: "wallpapers"
         color: Colors.muted
         font.family: "Iosevka"
         font.pixelSize: 13
         font.bold: true
      }

      Text {
         anchors.right: parent.right
         anchors.verticalCenter: title.verticalCenter
         anchors.rightMargin: 12
         text: root.files.length
         color: Colors.faint
         font.family: "Iosevka"
         font.pixelSize: 12
      }

      ListView {
         id: list

         anchors.fill: parent
         anchors.topMargin: title.height + 20
         anchors.margins: 8
         model: root.files
         spacing: 8
         clip: true
         focus: true
         boundsBehavior: Flickable.StopAtBounds
         highlightMoveDuration: 120

         Keys.onEscapePressed: Appearance.wallpaperPanelVisible = false
         Keys.onReturnPressed: root.choose(currentIndex)
         Keys.onEnterPressed: root.choose(currentIndex)
         Keys.onPressed: event => {
            if (event.key === Qt.Key_J) { incrementCurrentIndex(); event.accepted = true }
            if (event.key === Qt.Key_K) { decrementCurrentIndex(); event.accepted = true }
         }

         delegate: Item {
            id: card

            required property string modelData
            required property int index
            readonly property bool active: Appearance.wallpaper.endsWith("/" + modelData)
            readonly property bool selected: ListView.isCurrentItem
            property bool previewFailed: false

            width: ListView.view.width
            height: Math.round(width * 9 / 16)

            Rectangle {
               anchors.fill: parent
               radius: 4
               color: Colors.surface
               clip: true

               Image {
                  anchors.fill: parent
                  anchors.margins: 2
                  source: "file://" + Appearance.wallpaperDirectory + "/"
                        + (card.previewFailed ? card.modelData : "preview-" + root.baseName(card.modelData) + ".jpg")
                  sourceSize.width: 600
                  fillMode: Image.PreserveAspectCrop
                  asynchronous: true
                  onStatusChanged: if (status === Image.Error && !card.previewFailed) card.previewFailed = true
               }

               Rectangle {
                  anchors.fill: parent
                  radius: 4
                  color: "transparent"
                  border.width: card.selected || area.containsMouse ? 2 : 0
                  border.color: Colors.accent
               }

               Rectangle {
                  visible: card.active
                  anchors.right: parent.right
                  anchors.top: parent.top
                  anchors.margins: 8
                  width: 22
                  height: 22
                  radius: 11
                  color: Colors.accent

                  Text {
                     anchors.centerIn: parent
                     text: String.fromCodePoint(0xF012C)
                     color: Colors.background
                     font.family: "JetBrainsMono Nerd Font Mono"
                     font.pixelSize: 14
                  }
               }
            }

            MouseArea {
               id: area
               anchors.fill: parent
               hoverEnabled: true
               cursorShape: Qt.PointingHandCursor
               onClicked: root.choose(card.index)
            }
         }
      }
   }
}
