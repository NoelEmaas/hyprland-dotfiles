import QtQuick
import qs.core

Rectangle {
  id: root

  property Flickable view: null
  property bool atBottom: false
  property color surface: Theme.background

  readonly property real hidden: {
    if (!view || view.contentHeight <= view.height)
      return 0
    return atBottom ? view.contentHeight - view.height - view.contentY : view.contentY
  }

  parent: view
  z: 50
  width: view ? view.width : 0
  height: 28
  y: atBottom && view ? view.height - height : 0
  opacity: Math.max(0, Math.min(1, hidden / height))
  visible: opacity > 0
  gradient: Gradient {
    GradientStop { position: 0; color: root.atBottom ? "transparent" : root.surface }
    GradientStop { position: 1; color: root.atBottom ? root.surface : "transparent" }
  }
}
