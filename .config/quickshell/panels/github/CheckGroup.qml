import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property string label: ""
  property bool folded: false

  width: parent ? parent.width : 0
  height: 30

  Row {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.sm

    Label {
      text: root.label
      font.pixelSize: Style.font.body
      color: Theme.faint
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: root.folded ? Icons.right : Icons.down
      size: 12
      strokeWidth: 2.2
      color: Theme.faint
    }

    Label {
      visible: root.folded
      text: "A shows them"
      font.pixelSize: Style.font.body
      color: Theme.faint
      opacity: 0.7
    }
  }
}
