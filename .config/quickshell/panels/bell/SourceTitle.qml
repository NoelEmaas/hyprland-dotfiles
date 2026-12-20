import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Rectangle {
  id: root

  property Controller controller: null

  readonly property var source: controller.currentSource
  readonly property bool open: controller.pickerOpen

  width: row.implicitWidth + 14
  height: 26
  radius: Style.radius.control
  color: open ? Theme.hover : mouse.containsMouse ? Theme.tint(0.05) : "transparent"
  border.width: open ? 1 : 0
  border.color: Theme.tint(0.08)

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 7

    AppIcon {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.source !== null
      appId: root.source ? root.source.entry.app : ""
      name: root.source ? root.source.name : ""
      iconName: root.source ? root.source.entry.appIcon : ""
      size: 15
      color: Theme.text
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.source ? root.source.name : "All apps"
      font.pixelSize: Style.font.subheading
      font.weight: Style.weight.semibold
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.source !== null && root.controller.quietUntil(root.controller.filterKey) > 0
      size: 12
      strokeWidth: 2
      color: Theme.accent
      path: Icons.moon
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      size: 13
      strokeWidth: 2.2
      color: Theme.muted
      path: root.open ? Icons.up : Icons.down
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.controller.togglePicker()
  }
}
