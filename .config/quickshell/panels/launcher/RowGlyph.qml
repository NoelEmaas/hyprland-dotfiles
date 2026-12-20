import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property var row: null
  property real tile: 28

  width: tile
  height: tile
  radius: Math.round(tile / 4)
  color: Theme.group
  border.width: 1
  border.color: Theme.tint(0.06)

  AppIcon {
    anchors.centerIn: parent
    visible: root.row !== null && root.row.kind === "app"
    size: Math.round(root.tile * 0.64)
    iconName: root.row && root.row.appIcon ? root.row.appIcon : ""
    appId: root.row && root.row.entry ? String(root.row.entry.id || "") : ""
    name: root.row ? root.row.label : ""
    color: Theme.muted
  }

  Icon {
    anchors.centerIn: parent
    visible: root.row !== null && root.row.kind !== "app"
    path: root.row && root.row.icon ? root.row.icon : ""
    size: Math.round(root.tile * 0.54)
    color: Theme.muted
  }
}
