import QtQuick
import qs.ui

SheetPanel {
  id: root

  name: "github"
  contentWidth: 752
  contentHeight: view.implicitHeight
  controller: Controller {}

  GithubView {
    id: view
    controller: root.controller
    sheetHeight: root.sheetHeight
  }
}
