import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string text: ""
  property color tint: Theme.accent
  property bool outline: false
  property real progress: -1
  property string icon: ""
  property bool dotted: false

  readonly property color ink: outline ? Theme.muted : tint

  height: Style.size.badge
  radius: 12
  width: content.implicitWidth + 20
  color: outline ? "transparent" : Theme.alpha(tint, 0.14)
  border.width: outline ? 1 : 0
  border.color: Theme.tint(0.1)

  Row {
    id: content
    anchors.centerIn: parent
    spacing: Style.space.sm

    Rectangle {
      visible: root.dotted
      anchors.verticalCenter: parent.verticalCenter
      width: 6
      height: 6
      radius: 3
      color: root.tint
    }

    Canvas {
      id: ring
      visible: root.progress >= 0
      anchors.verticalCenter: parent.verticalCenter
      width: 11
      height: 11
      renderStrategy: Canvas.Cooperative
      onPaint: {
        const context = getContext("2d")
        context.reset()
        context.lineWidth = 2
        context.strokeStyle = Theme.tint(0.18)
        context.beginPath()
        context.arc(5.5, 5.5, 4.3, 0, Math.PI * 2)
        context.stroke()
        context.strokeStyle = root.tint
        context.beginPath()
        context.arc(5.5, 5.5, 4.3, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * Math.max(0.02, root.progress))
        context.stroke()
      }

      Connections {
        target: root
        function onProgressChanged() { ring.requestPaint() }
      }
    }

    Icon {
      visible: root.icon !== ""
      anchors.verticalCenter: parent.verticalCenter
      path: root.icon
      size: 12
      strokeWidth: 2
      color: root.ink
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.text
      font.pixelSize: Style.font.body
      font.weight: Style.weight.medium
      color: root.ink
    }
  }
}
