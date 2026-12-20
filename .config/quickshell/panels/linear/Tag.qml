import QtQuick
import qs.core
import qs.ui

Rectangle {
  property string name: ""
  property color dot: Theme.muted

  height: 22
  radius: 11
  width: content.implicitWidth + 16
  color: "transparent"
  border.width: 1
  border.color: Theme.tint(0.09)

  Row {
    id: content
    anchors.centerIn: parent
    spacing: Style.space.sm

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: 7
      height: 7
      radius: 3.5
      color: parent.parent.dot
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: parent.parent.name
      font.pixelSize: Style.font.body
      color: Theme.muted
    }
  }
}
