import QtQuick
import qs.core

Canvas {
  id: root

  property string type: "unstarted"
  property string name: ""
  property color tint: Theme.muted
  property real size: 14

  readonly property real progress: /review|qa|test|verif/i.test(name) ? 0.75 : 0.5

  function ring(context, center, radius) {
    context.beginPath()
    context.arc(center, center, radius, 0, Math.PI * 2)
  }

  function drawFinished(context, center, radius) {
    const k = width / 14
    ring(context, center, radius + 0.6)
    context.fill()
    context.strokeStyle = Theme.onColor
    context.lineWidth = 1.7
    context.lineCap = "round"
    context.beginPath()
    if (type === "completed") {
      context.moveTo(4.2 * k, 7.2 * k)
      context.lineTo(6.2 * k, 9.2 * k)
      context.lineTo(9.9 * k, 5.2 * k)
    } else {
      context.moveTo(5 * k, 5 * k)
      context.lineTo(9 * k, 9 * k)
      context.moveTo(9 * k, 5 * k)
      context.lineTo(5 * k, 9 * k)
    }
    context.stroke()
  }

  function drawOpen(context, center, radius) {
    ring(context, center, radius)
    context.stroke()
    if (type !== "started")
      return
    context.beginPath()
    context.moveTo(center, center)
    context.arc(center, center, radius - 2.2, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * progress)
    context.closePath()
    context.fill()
  }

  width: size
  height: size
  renderStrategy: Canvas.Cooperative
  onTypeChanged: requestPaint()
  onTintChanged: requestPaint()
  onNameChanged: requestPaint()
  onWidthChanged: requestPaint()
  onPaint: {
    const context = getContext("2d")
    const center = width / 2
    const radius = width / 2 - 1.1
    context.reset()
    context.lineWidth = 1.6
    context.strokeStyle = tint
    context.fillStyle = tint
    if (type === "backlog" || type === "triage") {
      context.setLineDash([1.8, 1.6])
      ring(context, center, radius)
      context.stroke()
    } else if (type === "completed" || type === "canceled") {
      drawFinished(context, center, radius)
    } else {
      drawOpen(context, center, radius)
    }
  }
}
