import QtQuick
import qs.core
import qs.ui

Rectangle {
  property string icon: ""
  property color iconColor: Theme.text

  width: Style.size.tileSmall
  height: Style.size.tileSmall
  radius: Style.radius.tileSmall
  color: Theme.group

  Icon {
    anchors.centerIn: parent
    path: parent.icon
    size: 16
    strokeWidth: 1.75
    color: parent.iconColor
  }
}
