import QtQuick
import qs.ui

DropPanel {
  id: root

  name: "clock"
  contentWidth: 348

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
    }

    ClockView {
      id: view
      width: parent.width
      controller: controller
      playing: root.opened
    }
  }
}
