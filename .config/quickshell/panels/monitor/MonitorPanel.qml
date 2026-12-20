import QtQuick
import qs.ui
import qs.services.monitor

DropPanel {
  id: root

  name: "monitor"
  contentWidth: 348

  PanelBody {
    panel: root
    controller: controller
    view: view
    maxHeight: 860

    Controller {
      id: controller
      displays: Displays
    }

    MonitorView {
      id: view
      width: parent.width
      height: parent.height
      displays: Displays
      controller: controller
      playing: root.opened
    }
  }
}
