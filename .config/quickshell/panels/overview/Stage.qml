import QtQuick
import qs.core
import qs.ui
import "Layout.js" as Layout

Item {
  id: root

  property Controller controller: null
  property bool live: true
  property Item sceneItem: null

  readonly property var places: {
    const sizes = controller.stageWindows.map(each => ({ x: each.x, y: each.y, w: each.w, h: each.h }))
    return Layout.arranged(sizes, width, height, 32, 40, 0.82) || Layout.stage(sizes, width, height, 28, 40, 0.82)
  }

  signal dragged(real x, real y)

  opacity: controller.shown
  scale: 0.98 + 0.02 * controller.shown

  Label {
    anchors.centerIn: parent
    visible: root.controller.stageWindows.length === 0
    text: "No windows on this workspace"
    color: Theme.light ? Theme.muted : Theme.faint
  }

  Repeater {
    model: root.controller.stageWindows

    StageCard {
      controller: root.controller
      place: root.places[index] || ({ x: 0, y: 0, w: 0, h: 0 })
      live: root.live
      sceneItem: root.sceneItem
      onDragged: (x, y) => root.dragged(x, y)
    }
  }
}
