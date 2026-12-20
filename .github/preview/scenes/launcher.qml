import QtQuick
import qs.preview
import qs.ui
import qs.panels.launcher

Shot {
  showBar: true

  Controller {
    id: controller
  }

  SheetBody {
    anchors.fill: parent
    contentWidth: 752
    contentHeight: layout.implicitHeight
    devicePixelRatio: Stage.pixelRatio

    LauncherView {
      id: layout
      controller: controller
    }
  }

  Timer {
    interval: 300
    running: true
    onTriggered: {
      controller.open({})
      controller.setQuery("o")
    }
  }
}
