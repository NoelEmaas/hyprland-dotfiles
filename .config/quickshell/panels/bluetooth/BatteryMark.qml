import QtQuick
import qs.core
import qs.ui

Row {
  id: root

  property real level: 0

  readonly property int percent: Math.round(Math.max(0, Math.min(1, level)) * 100)
  readonly property color fill: percent <= 20 ? Theme.red : Theme.text

  spacing: 5

  Item {
    width: 18
    height: 10
    anchors.verticalCenter: parent.verticalCenter

    Rectangle {
      width: 16
      height: 10
      radius: 2.5
      color: "transparent"
      border.width: 1.2
      border.color: Theme.muted

      Rectangle {
        x: 2
        y: 2
        width: Math.max(1, (parent.width - 4) * root.percent / 100)
        height: parent.height - 4
        radius: 1
        color: root.fill
      }
    }

    Rectangle {
      x: 16.5
      y: 3.5
      width: 1.5
      height: 3
      radius: 0.75
      color: Theme.muted
    }
  }

  Label {
    anchors.verticalCenter: parent.verticalCenter
    text: `${root.percent}%`
    color: Theme.muted
    font.pixelSize: Style.font.body
    font.features: { "tnum": 1 }
  }
}
