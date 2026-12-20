import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property real lineWidth: width - 130

  radius: Style.radius.card
  color: Theme.group
  border.width: 1
  border.color: Theme.tint(0.09)

  Skeleton {
    x: 8
    anchors.verticalCenter: parent.verticalCenter
    width: 48
    height: 48
    radius: 24
  }

  Column {
    x: 68
    anchors.verticalCenter: parent.verticalCenter
    spacing: 9

    Skeleton {
      width: root.lineWidth * 0.4
      height: 12
    }

    Skeleton {
      width: root.lineWidth * 0.26
      height: 8
      radius: Style.radius.line
    }
  }

  Skeleton {
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    width: 36
    height: 36
    radius: 18
  }
}
