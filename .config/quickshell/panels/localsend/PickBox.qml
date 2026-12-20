import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Rectangle {
  property bool checked: false

  width: visible ? 16 : 0
  height: 16
  radius: 5
  color: checked ? Theme.accent : "transparent"
  border.width: checked ? 0 : 1.5
  border.color: Theme.tint(0.3)

  Icon {
    visible: parent.checked
    anchors.centerIn: parent
    path: Icons.check
    size: 12
    strokeWidth: 2.6
    color: Theme.onColor
  }
}
