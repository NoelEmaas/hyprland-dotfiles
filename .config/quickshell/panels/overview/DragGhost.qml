import QtQuick
import qs.core

Item {
  id: root

  property Controller controller: null
  property bool live: true

  readonly property var item: controller.dragWindow

  visible: item !== null
  x: controller.dragX - width / 2
  y: controller.dragY - height / 2
  width: 220
  height: item ? width * item.h / item.w : 0
  opacity: 0.92

  WindowShot {
    anchors.fill: parent
    radius: 8
    source: root.live && root.item ? root.item.wayland : null
    appId: root.item ? root.item.appId : ""
  }

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: "transparent"
    border.width: 2
    border.color: Theme.accent
  }
}
