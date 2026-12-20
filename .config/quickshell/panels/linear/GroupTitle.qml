import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Row {
  id: root

  property var group: ({})

  spacing: Style.space.md

  StateMark {
    visible: root.group.kind === "status"
    anchors.verticalCenter: parent.verticalCenter
    type: root.group.state ? root.group.state.type : ""
    name: root.group.title || ""
    tint: root.group.state ? root.group.state.color : Theme.muted
  }

  PriorityMark {
    visible: root.group.kind === "priority"
    anchors.verticalCenter: parent.verticalCenter
    priority: root.group.prio || 0
  }

  Icon {
    visible: root.group.kind === "noproject"
    anchors.verticalCenter: parent.verticalCenter
    path: Icons.box
    size: 14
    strokeWidth: 1.9
    color: Theme.muted
  }

  Label {
    anchors.verticalCenter: parent.verticalCenter
    text: root.group.title || ""
    font.weight: Style.weight.semibold
  }

  Label {
    anchors.verticalCenter: parent.verticalCenter
    text: String(root.group.issues ? root.group.issues.length : 0)
    font.pixelSize: Style.font.body
    color: Theme.faint
  }
}
