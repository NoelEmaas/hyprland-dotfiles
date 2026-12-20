import QtQuick
import Quickshell
import qs.core
import qs.services.notifications

FloatingWindow {
  id: root

  property int settle: 1600
  property bool ready: true
  property bool showBar: false
  property bool backdrop: false
  property string open: ""
  property string wallpaper: ""
  property bool cropToPanel: false
  readonly property string wallpaperSource: "file://" + Paths.state + "/theme/" + (wallpaper ? "current/backgrounds/" + wallpaper : "background")
  default property alias content: stage.data

  implicitWidth: Quickshell.screens.length > 0 ? Quickshell.screens[0].width : 1280
  implicitHeight: Quickshell.screens.length > 0 ? Quickshell.screens[0].height : 800
  color: backdrop ? Theme.wallpaper : "transparent"

  NotificationService {}

  Item {
    id: frame
    anchors.fill: parent

    Image {
      visible: root.backdrop
      anchors.fill: parent
      source: root.wallpaperSource
      fillMode: Image.PreserveAspectCrop
      sourceSize.width: root.width * 2
    }

    BarStrip {
      visible: root.showBar
      width: parent.width
    }

    Item {
      id: stage
      anchors.fill: parent
      Component.onCompleted: Stage.overlay = stage
    }
  }

  Timer {
    interval: 300
    running: root.open !== ""
    onTriggered: Panels.open(root.open)
  }

  Timer {
    interval: root.settle
    running: root.ready
    onTriggered: frame.grabToImage(result => {
      result.saveToFile(Quickshell.env("OUT"))
      if (root.cropToPanel)
        stage.grabToImage(mask => {
          mask.saveToFile(Quickshell.env("MASK"))
          Qt.quit()
        })
      else
        Qt.quit()
    })
  }
}
