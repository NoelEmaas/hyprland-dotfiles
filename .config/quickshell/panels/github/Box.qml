import QtQuick
import qs.core

Rectangle {
  width: parent ? parent.width : 0
  radius: Style.radius.card
  color: Theme.box
  border.width: 1
  border.color: Theme.edge
  clip: true
}
