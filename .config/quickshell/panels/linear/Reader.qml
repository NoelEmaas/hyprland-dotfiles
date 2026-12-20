import QtQuick
import qs.core
import qs.ui

Flickable {
  id: root

  property Controller controller: null
  property real maxHeight: 0

  function scrollBy(delta) {
    contentY = Math.max(0, Math.min(Math.max(0, contentHeight - height), contentY + delta))
  }

  function scrollToTop() {
    contentY = 0
  }

  visible: controller.reading
  x: controller.side
  width: parent.width - controller.side * 2
  height: visible ? Math.min(page.height, maxHeight) : 0
  contentHeight: page.height
  clip: true
  boundsBehavior: Flickable.StopAtBounds

  Behavior on contentY {
    NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
  }

  EdgeFade {
    view: root
  }

  EdgeFade {
    view: root
    atBottom: true
  }

  Box {
    id: page
    height: blocks.implicitHeight + 40

    Blocks {
      id: blocks
      x: 22
      y: 20
      width: parent.width - 44
      blocks: root.controller.reading && root.controller.openDetail ? root.controller.openDetail.blocks : []
      images: root.controller.store.images
      onImageWanted: url => root.controller.store.requestImage(url)
    }
  }
}
