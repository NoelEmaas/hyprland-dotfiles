import QtQuick
import qs.core

Item {
  id: root

  property bool busy: false

  height: 2
  clip: true
  opacity: busy ? 1 : 0
  visible: opacity > 0

  Behavior on opacity {
    NumberAnimation { duration: Style.duration(Style.motion.slow); easing.type: Easing.OutCubic }
  }

  Rectangle {
    property real phase: 0

    width: root.width * 0.3
    height: 2
    radius: 1
    x: -width + (root.width + width) * phase
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: "transparent" }
      GradientStop { position: 0.5; color: Theme.accent }
      GradientStop { position: 1; color: "transparent" }
    }

    NumberAnimation on phase {
      from: 0
      to: 1
      duration: 1150
      loops: Animation.Infinite
      easing.type: Easing.InOutQuad
      running: root.busy && root.Window.window !== null && root.Window.window.visible
    }
  }
}
