import QtQuick
import qs.core

Rectangle {
  property bool hot: false

  height: Style.size.tile
  radius: Style.radius.bar
  color: Theme.group
  border.width: 1
  border.color: Theme.tint(0.06)

  Hover {
    hot: parent.hot
  }
}
