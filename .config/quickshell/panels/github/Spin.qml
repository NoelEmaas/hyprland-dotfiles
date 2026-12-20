import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property color color: Theme.accent
  property real size: 14

  width: size
  height: size

  Icon {
    id: icon
    anchors.fill: parent
    size: root.size
    strokeWidth: 2.6
    color: root.color
    body: `<circle cx="12" cy="12" r="8.5" stroke="${Theme.hex(Theme.track)}"/><path d="M12 3.5a8.5 8.5 0 0 1 8.5 8.5"/>`

    RotationAnimation on rotation {
      running: root.visible && root.Window.window !== null && root.Window.window.visible
      loops: Animation.Infinite
      from: 0
      to: 360
      duration: 900
    }
  }
}
