import QtQuick
import qs.core

Canvas {
  id: root

  property real barHeight: Style.size.bar
  property real devicePixelRatio: 1

  readonly property real corner: 16
  readonly property var shadow: [[2, 0.16], [5, 0.12], [9, 0.09], [14, 0.06], [20, 0.04]]
  readonly property string outline: `M0 0 H${width} V${barHeight + corner}`
    + ` A${corner} ${corner} 0 0 0 ${width - corner} ${barHeight}`
    + ` H${corner}`
    + ` A${corner} ${corner} 0 0 0 0 ${barHeight + corner} Z`

  function fillOutline(context, dx, dy) {
    context.save()
    context.translate(dx, dy)
    context.path = outline
    context.fill()
    context.restore()
  }

  renderStrategy: Canvas.Cooperative
  onOutlineChanged: requestPaint()
  onPaint: {
    const context = getContext("2d")
    const step = 1.5 / Math.max(1, devicePixelRatio)
    context.reset()
    for (const [offset, alpha] of shadow) {
      context.fillStyle = Theme.shade(alpha)
      fillOutline(context, 0, offset)
    }
    context.fillStyle = Theme.solidWindowBorder
    for (const [dx, dy] of [[0, step], [step, 0], [-step, 0]])
      fillOutline(context, dx, dy)
    context.fillStyle = Theme.background
    fillOutline(context, 0, 0)
  }

  Connections {
    target: Theme
    function onValuesChanged() { root.requestPaint() }
  }
}
