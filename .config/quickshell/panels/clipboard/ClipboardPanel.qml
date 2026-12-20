import QtQuick
import qs.ui

SheetPanel {
  id: root

  name: "clipboard"
  contentWidth: 752
  contentHeight: view.implicitHeight
  controller: Controller {}

  ClipboardView {
    id: view
    controller: root.controller
  }
}
