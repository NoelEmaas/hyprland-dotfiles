import QtQuick
import qs.core

Pill {
  id: button

  property string icon: ""
  property bool armed: false
  property color armedColor: Theme.text

  signal activated()

  width: height
  color: armed ? Theme.alpha(armedColor, 0.18) : (area.containsMouse ? Theme.tint(0.1) : Theme.dim(0.5))
  border.color: armed ? Theme.alpha(armedColor, 0.6) : Theme.tint(0.08)

  Glyph {
    anchors.centerIn: parent
    path: button.icon
    size: 17
    color: button.armed ? button.armedColor : Theme.alpha(Theme.text, 0.85)
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    onClicked: button.activated()
  }
}
