import QtQuick
import qs.ui

DropPanel {
  id: root

  name: "music"
  contentWidth: 328

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
    }

    MusicView {
      id: view
      width: parent.width
      controller: controller
    }
  }
}
