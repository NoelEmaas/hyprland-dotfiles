import QtQuick
import qs.preview
import qs.ui
import qs.panels.spotify

Shot {
  showBar: true
  settle: 2400

  Controller {
    id: controller
  }

  SheetBody {
    anchors.fill: parent
    contentWidth: 640
    contentHeight: layout.implicitHeight

    SpotifyView {
      id: layout
      controller: controller
    }
  }

  Timer {
    interval: 300
    running: true
    onTriggered: controller.open()
  }
}
