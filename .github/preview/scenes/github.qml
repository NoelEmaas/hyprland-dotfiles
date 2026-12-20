import QtQuick
import qs.preview
import qs.ui
import qs.panels.github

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

    GithubView {
      id: layout
      controller: controller
      sheetHeight: body.height
    }
  }

  Timer {
    interval: 300
    running: true
    onTriggered: {
      controller.store.save({ repo: "brightfold/api" })
      controller.open()
    }
  }

  Timer {
    interval: 1000
    running: true
    onTriggered: controller.select(0)
  }
}
