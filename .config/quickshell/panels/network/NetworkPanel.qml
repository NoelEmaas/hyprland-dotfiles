import QtQuick
import qs.ui
import qs.services.network

DropPanel {
  id: root

  name: "network"
  contentWidth: 348

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
      store: NetworkStatus
    }

    NetworkView {
      id: view
      width: parent.width
      controller: controller
    }
  }
}
