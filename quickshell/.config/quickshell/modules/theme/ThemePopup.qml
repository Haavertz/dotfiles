import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel
import QtQuick

import "../../services"

PopupWindow {
   id: root

   readonly property alias hovered: hover.hovered

   implicitWidth: content.implicitWidth + 16
   implicitHeight: content.implicitHeight + 16
   visible: false
   color: "transparent"

   function swatchesOf(colors) {
      return [1, 2, 3, 4, 5, 6].map(n => colors["color" + n])
   }

   FolderListModel {
      id: themes
      folder: "file://" + Appearance.themesDirectory
      nameFilters: ["*.json"]
      showDirs: false
      sortField: FolderListModel.Name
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
         anchors.centerIn: parent
         spacing: 2

         Text {
            leftPadding: 8
            bottomPadding: 4
            text: "temas"
            color: Colors.muted
            font.family: "Iosevka"
            font.pixelSize: 13
            font.bold: true
         }

         Repeater {
            model: themes

            ThemeRow {
               id: row

               required property string fileName
               required property string filePath
               readonly property string key: fileName.replace(/\.json$/, "")
               readonly property var themeData: {
                  try { return JSON.parse(file.text()) } catch (error) { return null }
               }

               label: themeData?.name ?? key
               active: Appearance.theme === key
               swatches: themeData ? root.swatchesOf(themeData.colors) : []
               onClicked: Appearance.setTheme(key)

               FileView {
                  id: file
                  path: row.filePath
                  blockLoading: true
               }
            }
         }

         Rectangle {
            width: parent.width
            height: 1
            color: Colors.surface
         }

         ThemeRow {
            label: "Pywal"
            hint: "wallpaper"
            active: Appearance.theme === "pywal"
            onClicked: Appearance.setTheme("pywal")
         }
      }
   }
}
