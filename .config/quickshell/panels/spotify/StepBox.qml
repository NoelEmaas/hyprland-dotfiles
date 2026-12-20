import QtQuick
import qs.core

Rectangle {
  width: parent ? parent.width : 0
  radius: Style.radius.card
  color: Theme.group
  border.width: 1
  border.color: Theme.tint(0.09)
}
