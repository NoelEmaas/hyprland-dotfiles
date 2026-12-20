import QtQuick
import Quickshell
import qs.core
import qs.ui
import ".."

BarItem {
  implicitWidth: tile.width

  Tile {
    id: tile
    anchors.verticalCenter: parent.verticalCenter
    width: Style.size.tile
    hot: mouse.containsMouse
    scale: mouse.pressed ? 0.94 : 1

    Behavior on scale {
      NumberAnimation { duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
    }

    Icon {
      anchors.centerIn: parent
      size: 16
      body: `<g fill="${Theme.hex(Theme.text)}">`
        + '<rect x="4" y="4" width="6.5" height="6.5" rx="2"/>'
        + '<rect x="13.5" y="4" width="6.5" height="6.5" rx="2"/>'
        + '<rect x="4" y="13.5" width="6.5" height="6.5" rx="2"/>'
        + '<rect x="13.5" y="13.5" width="6.5" height="6.5" rx="2" opacity="0.45"/></g>'
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      onClicked: event => {
        if (event.button === Qt.RightButton)
          Quickshell.execDetached([Settings.terminal])
        else
          Panels.toggle("launcher")
      }
    }
  }
}
