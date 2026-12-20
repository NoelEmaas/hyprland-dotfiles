import QtQuick
import qs.ui
import qs.services.power

DropPanel {
  id: root

  name: "power"
  contentWidth: 348

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
      battery: Battery
    }

    PowerView {
      id: view
      width: parent.width
      height: parent.height
      battery: Battery
      controller: controller
      playing: root.opened
    }
  }
}
