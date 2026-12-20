import QtQuick
import qs.preview
import qs.ui
import qs.panels.linear

Shot {
  showBar: true
  settle: 2400

  Controller {
    id: controller
  }

  SheetBody {
    id: body
    anchors.fill: parent
    contentWidth: 680
    contentHeight: layout.implicitHeight

    LinearView {
      id: layout
      controller: controller
      sheetHeight: body.height
    }
  }

  Timer {
    interval: 300
    running: true
    onTriggered: controller.open()
  }

  Timer {
    interval: 900
    running: true
    onTriggered: controller.move(1)
  }
}
