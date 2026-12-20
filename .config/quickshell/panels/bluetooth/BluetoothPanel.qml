import QtQuick
import qs.ui
import qs.services.bluetooth

DropPanel {
  id: root

  name: "bluetooth"
  contentWidth: 348

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
      store: BluetoothStatus
    }

    BluetoothView {
      id: view
      width: parent.width
      controller: controller
    }
  }
}
