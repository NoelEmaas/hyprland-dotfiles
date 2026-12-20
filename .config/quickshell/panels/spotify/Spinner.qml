import QtQuick
import qs.core

Item {
  id: root

  property bool spinning: false

  width: 26
  height: 26

  Canvas {
    id: arc
    anchors.centerIn: parent
    width: 16
    height: 16

    readonly property color track: Theme.divider
    readonly property color stroke: Theme.accent

    onTrackChanged: requestPaint()
    onStrokeChanged: requestPaint()
    onPaint: {
      const context = getContext("2d")
      context.reset()
      context.lineWidth = 1.75
      context.lineCap = "round"
      context.strokeStyle = track
      context.beginPath()
      context.arc(8, 8, 6.25, 0, Math.PI * 2)
      context.stroke()
      context.strokeStyle = stroke
      context.beginPath()
      context.arc(8, 8, 6.25, -Math.PI / 2, -Math.PI / 2 + Math.PI * 0.56)
      context.stroke()
    }

    RotationAnimator on rotation {
      from: 0
      to: 360
      duration: 800
      loops: Animation.Infinite
      running: root.visible && root.spinning && Settings.animations
    }
  }
}
