import QtQuick
import qs.core
import qs.ui
import "../../services/weather/Weather.js" as Weather

Rectangle {
  id: root

  property string kind: "cloud"
  property real iconSize: 13
  property real iconStroke: 2.2
  property bool lit: false

  readonly property var palette: Weather.tileFor(kind)

  gradient: Gradient {
    GradientStop { position: 0; color: root.lit ? root.palette.bottom : root.palette.top }
    GradientStop { position: 1; color: root.lit ? root.palette.top : root.palette.bottom }
  }

  Rectangle {
    visible: root.lit
    anchors.fill: parent
    anchors.margins: 1
    radius: root.radius - 1
    gradient: Gradient {
      GradientStop { position: 0; color: Theme.alpha(Theme.white, 0.18) }
      GradientStop { position: 0.5; color: "transparent" }
    }
  }

  Icon {
    anchors.centerIn: parent
    path: root.palette.icon
    size: root.iconSize
    strokeWidth: root.iconStroke
    color: root.palette.ink
  }
}
