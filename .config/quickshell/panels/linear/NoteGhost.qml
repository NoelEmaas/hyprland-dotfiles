import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  required property int index
  property real lineWidth: 0.5

  width: parent ? parent.width : 0
  height: 60

  Rectangle {
    visible: root.index > 0
    width: parent.width
    height: 1
    color: Theme.edge
  }

  Skeleton {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    width: 30
    height: 30
    radius: 15
  }

  Skeleton {
    x: 58
    y: 18
    width: (root.width - 140) * root.lineWidth
    height: 10
  }

  Skeleton {
    x: 58
    y: 35
    width: (root.width - 140) * root.lineWidth * 0.6
    height: 8
    radius: Style.radius.line
  }
}
