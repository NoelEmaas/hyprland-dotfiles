import QtQuick
import qs.core
import qs.ui

Rectangle {
  property string text: ""

  width: parent ? parent.width : 0
  height: Style.size.row
  radius: Style.radius.group
  color: Theme.group

  Label {
    x: 12
    width: parent.width - 24
    anchors.verticalCenter: parent.verticalCenter
    text: parent.text
    color: Theme.muted
  }
}
