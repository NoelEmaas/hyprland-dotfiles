import QtQuick
import qs.core
import qs.ui

Icon {
  id: root

  property bool spinning: false

  path: "M21 12a9 9 0 1 1-6.2-8.6"
  size: 12
  strokeWidth: 2
  color: Theme.muted

  RotationAnimator on rotation {
    from: 0
    to: 360
    duration: Style.duration(900)
    loops: Animation.Infinite
    running: root.spinning && root.visible && Settings.animations
  }
}
