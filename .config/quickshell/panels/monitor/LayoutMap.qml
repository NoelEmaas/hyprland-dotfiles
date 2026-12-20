import QtQuick
import "../../services/monitor/Monitor.js" as Monitor

Item {
  id: root

  property var displays: null
  property Controller controller: null
  property bool hasCursor: false

  readonly property var rects: displays.shownRects
  readonly property var bounds: rects.length > 0 ? Monitor.layoutBounds(rects) : { x: 0, y: 0, w: 1, h: 1 }
  readonly property real ratio: Math.min(width * 0.8 / Math.max(1, bounds.w), 100 / Math.max(1, bounds.h))
  readonly property real stackStep: 6
  readonly property int stackDepth: Math.max(0, ...rects.map(rect => (displays.mirroredBy[rect.name] || []).length))
  readonly property real offsetX: (width - bounds.w * ratio - stackDepth * stackStep) / 2
  readonly property real offsetY: (height - bounds.h * ratio + stackDepth * stackStep) / 2

  function toLayout(x, y) {
    return { x: bounds.x + (x - offsetX) / ratio, y: bounds.y + (y - offsetY) / ratio }
  }

  implicitHeight: bounds.h * ratio + stackDepth * stackStep

  Repeater {
    model: root.rects

    ScreenCard {
      required property var modelData

      map: root
      displays: root.displays
      controller: root.controller
      rect: modelData
    }
  }
}
