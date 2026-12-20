pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root

  property int users: 0
  property real phase: 0

  NumberAnimation on phase {
    from: 0
    to: 1
    duration: 1500
    loops: Animation.Infinite
    easing.type: Easing.InOutSine
    running: root.users > 0 && Settings.animations
  }
}
