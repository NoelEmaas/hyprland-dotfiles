import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  required property int index
  property real titleWidth: 0.5

  width: parent ? parent.width : 0
  height: 54

  Rectangle {
    visible: root.index > 0
    width: parent.width
    height: 1
    color: Theme.edge
  }

  Skeleton {
    x: 15
    anchors.verticalCenter: parent.verticalCenter
    width: 16
    height: 16
    radius: 8
  }

  Column {
    x: 43
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.md

    Skeleton {
      width: (root.width - 160) * root.titleWidth
      height: 9
    }

    Skeleton {
      width: 150
      height: 7
      radius: Style.radius.line
    }
  }

  Skeleton {
    anchors.right: parent.right
    anchors.rightMargin: 40
    anchors.verticalCenter: parent.verticalCenter
    width: 38
    height: 8
  }
}
