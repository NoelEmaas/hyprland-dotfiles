import QtQuick
import qs.core
import qs.ui

DropPanel {
  id: root

  name: "profile"
  contentWidth: 296
  padding: Style.space.md

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
      live: root.opened
    }

    ProfileView {
      id: view
      width: parent.width
      controller: controller
      playing: root.opened
    }
  }
}
