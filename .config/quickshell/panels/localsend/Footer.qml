import QtQuick
import qs.core
import qs.ui

HintBar {
  id: root

  property Controller controller: null

  width: parent ? parent.width : 0
  hints: controller.hints
  message: controller.flash.message
  alarming: controller.flash.alarming

  Label {
    visible: root.message === ""
    anchors.right: parent.right
    anchors.rightMargin: 28
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: -1
    font.pixelSize: Style.font.body
    color: Theme.muted
    text: "Visible as " + (root.controller.store.alias || "…")
  }
}
