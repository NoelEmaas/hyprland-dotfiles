import QtQuick
import qs.ui
import qs.services.audio

DropPanel {
  id: root

  name: "audio"
  contentWidth: 348

  PanelBody {
    panel: root
    controller: controller
    view: view
    maxHeight: 700

    Controller {
      id: controller
      mixer: Mixer
    }

    AudioView {
      id: view
      width: parent.width
      height: parent.height
      mixer: Mixer
      controller: controller
      playing: root.opened
    }
  }
}
