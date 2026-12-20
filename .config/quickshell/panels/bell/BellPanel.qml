import QtQuick
import qs.ui

DropPanel {
  id: root

  name: "notifications"
  contentWidth: 408

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
      live: root.opened
    }

    BellView {
      id: view
      width: parent.width
      height: parent.height
      controller: controller
      pinned: root.opened && !root.yielding
    }
  }
}
