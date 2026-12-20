import QtQuick
import qs.ui

SheetPanel {
  id: root

  name: "spotify"
  contentWidth: 640
  contentHeight: view.implicitHeight
  controller: Controller {}

  SpotifyView {
    id: view
    controller: root.controller
  }
}
