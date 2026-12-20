import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  required property int index
  property real titleWidth: 0.5

  width: parent ? parent.width : 0
  height: 46

  Rectangle {
    visible: root.index > 0
    width: parent.width
    height: 1
    color: Theme.edge
  }

  Skeleton {
    x: 15
    anchors.verticalCenter: parent.verticalCenter
    width: 14
    height: 14
  }

  Skeleton {
    x: 41
    anchors.verticalCenter: parent.verticalCenter
    width: 52
    height: 8
    radius: Style.radius.line
  }

  Skeleton {
    x: 117
    anchors.verticalCenter: parent.verticalCenter
    width: (root.width - 200) * root.titleWidth
    height: 10
  }

  Skeleton {
    anchors.right: parent.right
    anchors.rightMargin: 40
    anchors.verticalCenter: parent.verticalCenter
    width: 18
    height: 18
    radius: 9
  }
}
