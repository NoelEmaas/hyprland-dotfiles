import QtQuick
import qs.core

Item {
  id: root

  property real value: 0
  property real minimum: 0
  property real maximum: 1
  property real step: 0.05
  property bool integer: false
  property bool dragging: false
  property real liveValue: value
  property color fillColor: Theme.accent
  property real knobSize: 4

  readonly property real range: Math.max(0.0001, maximum - minimum)
  readonly property real progress: Math.max(0, Math.min(1, (liveValue - minimum) / range))

  signal moved(real value)
  signal released(real value)
  signal rightClicked()

  function clamp(raw) {
    const rounded = integer ? Math.round(raw) : raw
    return Math.max(minimum, Math.min(maximum, rounded))
  }

  function valueAt(x) {
    if (level.width <= 0)
      return minimum
    const fraction = Math.max(0, Math.min(1, (x - level.x) / level.width))
    return clamp(minimum + (LayoutMirroring.enabled ? 1 - fraction : fraction) * range)
  }

  function slideTo(next) {
    liveValue = next
    moved(next)
  }

  onValueChanged: if (!dragging) liveValue = value

  implicitWidth: 200
  implicitHeight: 24

  Stripes {
    id: level
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: root.knobSize / 2
    anchors.rightMargin: root.knobSize / 2
    anchors.verticalCenter: parent.verticalCenter
    height: 14
    progress: root.progress
    color: root.fillColor
    hot: mouse.containsMouse || root.dragging
    animate: !root.dragging
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    onPressed: event => {
      if (event.button !== Qt.LeftButton)
        return
      root.dragging = true
      root.slideTo(root.valueAt(event.x))
    }
    onPositionChanged: event => {
      if (root.dragging)
        root.slideTo(root.valueAt(event.x))
    }
    onReleased: event => {
      if (event.button !== Qt.LeftButton)
        return
      root.dragging = false
      root.released(root.liveValue)
      root.liveValue = root.value
    }
    onCanceled: {
      if (!root.dragging)
        return
      root.dragging = false
      root.liveValue = root.value
    }
    onClicked: event => {
      if (event.button === Qt.RightButton)
        root.rightClicked()
    }
    onWheel: event => {
      if (event.angleDelta.y === 0)
        return
      const next = root.clamp(root.liveValue + (event.angleDelta.y > 0 ? root.step : -root.step))
      root.slideTo(next)
      root.released(next)
    }
  }
}
