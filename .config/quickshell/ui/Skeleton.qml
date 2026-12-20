import QtQuick
import Quickshell.Widgets
import qs.core

ClippingRectangle {
  id: root

  readonly property bool shining: visible && Window.window !== null && Window.window.visible
  property bool counted: false

  function count(active) {
    if (active === counted)
      return
    counted = active
    Shimmer.users += active ? 1 : -1
  }

  radius: 4
  color: Theme.tint(Theme.light ? 0.06 : 0.055)
  onShiningChanged: count(shining)
  Component.onCompleted: count(shining)
  Component.onDestruction: count(false)

  Rectangle {
    width: Math.max(80, root.width * 0.6)
    height: root.height
    x: -width + (root.width + width) * Shimmer.phase
    visible: Settings.animations
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: "transparent" }
      GradientStop { position: 0.5; color: Theme.alpha(Theme.white, Theme.light ? 0.7 : 0.05) }
      GradientStop { position: 1; color: "transparent" }
    }
  }
}
