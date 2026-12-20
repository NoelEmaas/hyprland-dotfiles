import QtQuick
import qs.ui

DropPanel {
  id: root

  name: "weather"
  contentWidth: 352

  PanelBody {
    panel: root
    controller: controller
    view: view

    Controller {
      id: controller
    }

    WeatherView {
      id: view
      width: parent.width
      playing: root.opened
    }
  }
}
