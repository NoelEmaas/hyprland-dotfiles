import QtQuick
import qs.preview
import qs.ui
import qs.panels.localsend

Shot {
  showBar: true
  settle: 2400

  Controller {
    id: controller
  }

  SheetBody {
    id: body
    anchors.fill: parent
    contentWidth: 752
    contentHeight: layout.implicitHeight

    LocalSendView {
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
}
