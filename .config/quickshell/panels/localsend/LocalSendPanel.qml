import QtQuick
import qs.ui

SheetPanel {
  id: root

  name: "localsend"
  contentWidth: 752
  contentHeight: view.implicitHeight
  controller: Controller {}

  LocalSendView {
    id: view
    controller: root.controller
    sheetHeight: root.sheetHeight
  }
}
