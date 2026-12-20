import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property bool narrowed: controller.page === "search" ? controller.scope !== "all" : controller.page === "section" && controller.section !== "home"
  readonly property color ink: narrowed ? Theme.accent : Theme.text

  width: row.implicitWidth + 24
  height: 36

  RaisedTile {
    anchors.fill: parent
    radius: 11
    hot: mouse.containsMouse || root.controller.menuOpen
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 7

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      size: 14
      strokeWidth: 1.75
      path: root.controller.menuCurrentItem.icon || Icons.home
      color: root.ink
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.controller.page === "open" ? "Back" : root.controller.menuCurrentItem.label || ""
      color: root.ink
      font.weight: Style.weight.medium
    }

    Icon {
      visible: root.controller.page !== "open"
      anchors.verticalCenter: parent.verticalCenter
      size: 12
      strokeWidth: 1.75
      path: root.controller.menuOpen ? Icons.up : Icons.updown
      color: Theme.faint
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.controller.pressScope()
  }
}
