import QtQuick
import Quickshell
import qs.core
import qs.ui
import qs.panels.profile
import ".."

BarItem {
  id: root

  readonly property string userName: Quickshell.env("USER") || ""

  implicitWidth: Style.size.tile

  Tile {
    id: tile
    anchors.verticalCenter: parent.verticalCenter
    width: Style.size.tile
    radius: Style.size.tile / 2
    hot: mouse.containsMouse || panel.opened

    Avatar {
      anchors.centerIn: parent
      size: 24
      initial: root.userName.charAt(0).toUpperCase() || "?"
      scale: mouse.pressed ? 0.9 : 1

      Behavior on scale {
        NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onEntered: if (root.bar && !panel.opened) root.bar.showTooltip(tile, root.userName)
      onExited: if (root.bar) root.bar.hideTooltip(tile)
      onClicked: {
        if (root.bar)
          root.bar.hideTooltip(tile)
        panel.toggle()
      }
    }
  }

  ProfilePanel {
    id: panel
    screen: root.QsWindow.window ? root.QsWindow.window.screen : null
    anchorItem: root
  }
}
