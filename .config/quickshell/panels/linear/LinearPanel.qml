import QtQuick
import qs.ui

SheetPanel {
  id: root

  name: "linear"
  contentWidth: 680
  contentHeight: view.implicitHeight
  controller: Controller {}

  LinearView {
    id: view
    controller: root.controller
    sheetHeight: root.sheetHeight
  }
}
