import QtQuick
import qs.core

Rectangle {
  id: root

  property Controller controller: null
  property real shown: 0

  visible: shown > 0 && controller.store.ready
  opacity: shown
  layer.enabled: shown > 0 && shown < 1
  transform: [
    Scale { origin.x: 40; origin.y: 0; xScale: 0.96 + 0.04 * root.shown; yScale: 0.96 + 0.04 * root.shown },
    Translate { y: -6 * (1 - root.shown) }
  ]
  z: 5
  x: controller.side + 2
  width: 280
  height: column.implicitHeight + 12
  radius: 14
  color: Theme.light ? Theme.raised : Theme.group
  border.width: 1
  border.color: Theme.tint(0.1)

  Connections {
    target: root.controller
    function onMenuOpenChanged() {
      entering.stop()
      leaving.stop()
      if (root.controller.menuOpen)
        entering.restart()
      else
        leaving.restart()
    }
  }

  NumberAnimation {
    id: entering
    target: root
    property: "shown"
    to: 1
    duration: Style.duration(190)
    easing.type: Easing.Bezier
    easing.bezierCurve: Style.easeOut
  }

  NumberAnimation {
    id: leaving
    target: root
    property: "shown"
    to: 0
    duration: Style.duration(130)
    easing.type: Easing.Bezier
    easing.bezierCurve: Style.easeExit
  }

  MouseArea {
    anchors.fill: parent
  }

  Column {
    id: column
    x: 6
    y: 6
    width: parent.width - 12

    Repeater {
      model: root.controller.menuItems

      MenuRow {
        controller: root.controller
      }
    }
  }
}
