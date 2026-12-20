import QtQuick
import qs.core

Item {
  id: gauge

  property real level: 0
  property bool charging: false

  readonly property color outline: Theme.alpha(Theme.muted, 0.6)

  width: 25
  height: 11

  Rectangle {
    width: 22
    height: 11
    radius: 3.5
    color: "transparent"
    border.width: 1.5
    border.color: gauge.outline

    Rectangle {
      x: 2.5
      y: 2.5
      height: parent.height - 5
      width: Math.max(1.5, (parent.width - 5) * gauge.level / 100)
      radius: 1.5
      color: gauge.charging ? Theme.green : (gauge.level <= 15 ? Theme.red : Theme.muted)
    }
  }

  Rectangle {
    x: 23
    y: 3.5
    width: 2
    height: 4
    radius: 1
    color: gauge.outline
  }
}
