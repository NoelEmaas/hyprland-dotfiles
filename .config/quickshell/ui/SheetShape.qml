import QtQuick
import QtQuick.Effects
import qs.core

Item {
  id: root

  property real bodyWidth: 0
  property real bodyHeight: 0
  property real devicePixelRatio: 1
  property bool live: true

  readonly property real shoulder: 14
  readonly property real corner: 18
  readonly property real margin: 40
  readonly property real leftEdge: margin + shoulder
  readonly property real rightEdge: leftEdge + bodyWidth
  readonly property real bottomEdge: bodyHeight + 1
  readonly property string outline: `M${margin} 0`
    + ` A${shoulder} ${shoulder} 0 0 1 ${leftEdge} ${shoulder}`
    + ` V${bottomEdge - corner}`
    + ` A${corner} ${corner} 0 0 0 ${leftEdge + corner} ${bottomEdge}`
    + ` H${rightEdge - corner}`
    + ` A${corner} ${corner} 0 0 0 ${rightEdge} ${bottomEdge - corner}`
    + ` V${shoulder}`
    + ` A${shoulder} ${shoulder} 0 0 1 ${rightEdge + shoulder} 0 Z`

  x: -shoulder - margin
  y: -1
  width: bodyWidth + 2 * (shoulder + margin)
  height: bodyHeight + 1 + margin

  function repaint() {
    fill.requestPaint()
    border.requestPaint()
  }

  onWidthChanged: repaint()
  onHeightChanged: repaint()

  Connections {
    target: Theme
    function onValuesChanged() { root.repaint() }
  }

  Canvas {
    id: fill
    anchors.fill: parent
    renderStrategy: Canvas.Cooperative
    onPaint: {
      const context = getContext("2d")
      context.reset()
      context.fillStyle = Theme.background
      context.path = root.outline
      context.fill()
    }
    Component.onCompleted: requestPaint()
    layer.enabled: root.live
    layer.effect: MultiEffect {
      shadowEnabled: true
      shadowColor: Theme.shade(0.8)
      blurMax: 40
      shadowBlur: 1.0
      shadowVerticalOffset: 14
    }
  }

  Canvas {
    id: border
    anchors.fill: parent
    renderStrategy: Canvas.Cooperative
    onPaint: {
      const context = getContext("2d")
      const step = 1.5 / Math.max(1, root.devicePixelRatio)
      context.reset()
      context.fillStyle = Theme.solidWindowBorder
      for (const [dx, dy] of [[0, step], [-step, 0], [step, 0]]) {
        context.save()
        context.translate(dx, dy)
        context.path = root.outline
        context.fill()
        context.restore()
      }
      context.fillStyle = Theme.background
      context.path = root.outline
      context.fill()
    }
    Component.onCompleted: requestPaint()
  }
}
