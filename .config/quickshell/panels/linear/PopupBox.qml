import QtQuick
import QtQuick.Effects
import qs.core

Item {
  id: root

  default property alias content: box.data
  property alias radius: box.radius

  RectangularShadow {
    anchors.fill: box
    anchors.topMargin: 8
    anchors.bottomMargin: -8
    radius: box.radius
    blur: 24
    color: Theme.shade(0.55)
  }

  Rectangle {
    id: box
    anchors.fill: parent
    radius: Style.radius.menu
    clip: true
    color: Theme.menu
    border.width: 1
    border.color: Theme.tint(0.1)
  }
}
