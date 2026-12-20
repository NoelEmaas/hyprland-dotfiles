import QtQuick
import QtQuick.Effects
import qs.core

Item {
  id: root

  property string outline: ""
  property real devicePixelRatio: 1

  function fillPath(context, dx, dy) {
    context.save()
    context.translate(dx, dy)
    context.path = outline
    context.fill()
    context.restore()
  }

  onOutlineChanged: {
    shadow.requestPaint()
    body.requestPaint()
  }

  Connections {
    target: Theme
    function onValuesChanged() {
      shadow.requestPaint()
      body.requestPaint()
    }
  }

  Canvas {
    id: shadow
    anchors.fill: parent
    renderStrategy: Canvas.Cooperative
    layer.enabled: true
    layer.effect: MultiEffect {
      shadowEnabled: true
      shadowColor: Theme.shade(0.8)
      blurMax: 40
      shadowBlur: 1.0
      shadowVerticalOffset: 14
    }
    onPaint: {
      const context = getContext("2d")
      context.reset()
      context.fillStyle = Theme.background
      root.fillPath(context, 0, 0)
    }
  }

  Canvas {
    id: body
    anchors.fill: parent
    renderStrategy: Canvas.Cooperative
    onPaint: {
      const context = getContext("2d")
      const step = 1.5 / Math.max(1, root.devicePixelRatio)
      context.reset()
      for (const [offset, amount] of [[1, 0.35], [3, 0.2]]) {
        context.fillStyle = Theme.shade(amount)
        root.fillPath(context, 0, offset)
      }
      context.fillStyle = Theme.solidWindowBorder
      for (const [dx, dy] of [[0, step], [-step, 0], [step, 0]])
        root.fillPath(context, dx, dy)
      context.fillStyle = Theme.background
      root.fillPath(context, 0, 0)
    }
  }
}
