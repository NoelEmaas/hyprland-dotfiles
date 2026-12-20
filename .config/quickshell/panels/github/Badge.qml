import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string text: ""
  property color tint: Theme.muted
  property bool spinning: false

  height: Style.size.badge
  radius: 12
  width: content.implicitWidth + 18
  color: Theme.alpha(tint, 0.14)

  Row {
    id: content
    anchors.centerIn: parent
    spacing: Style.space.sm

    Spin {
      visible: root.spinning
      anchors.verticalCenter: parent.verticalCenter
      size: 11
      color: root.tint
    }

    Rectangle {
      visible: !root.spinning
      anchors.verticalCenter: parent.verticalCenter
      width: 6
      height: 6
      radius: 3
      color: root.tint
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.text
      font.pixelSize: Style.font.body
      font.weight: Style.weight.semibold
      color: root.tint
    }
  }
}
