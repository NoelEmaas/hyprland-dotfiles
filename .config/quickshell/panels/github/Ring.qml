import QtQuick
import qs.core

Canvas {
  id: root

  property var parts: []

  width: 28
  height: 28
  renderStrategy: Canvas.Cooperative
  onPartsChanged: requestPaint()
  onPaint: {
    const context = getContext("2d")
    context.reset()
    context.lineWidth = 3.2
    const center = width / 2
    const radius = width / 2 - 3
    context.strokeStyle = Theme.track
    context.beginPath()
    context.arc(center, center, radius, 0, Math.PI * 2)
    context.stroke()
    const gap = parts.length > 1 ? 0.09 : 0
    let start = -Math.PI / 2
    for (const part of parts) {
      const sweep = part.size * Math.PI * 2
      if (sweep - gap > 0.02) {
        context.strokeStyle = Theme[part.tone]
        context.beginPath()
        context.arc(center, center, radius, start + gap / 2, start + sweep - gap / 2)
        context.stroke()
      }
      start += sweep
    }
  }
}
