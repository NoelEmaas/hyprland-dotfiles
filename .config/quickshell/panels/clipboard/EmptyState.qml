import QtQuick
import qs.core
import qs.ui
import "Clipboard.js" as Clip

Column {
  id: root

  property Controller controller: null

  spacing: Style.space.lg

  RaisedTile {
    anchors.horizontalCenter: parent.horizontalCenter
    width: 52
    height: 52
    radius: 14

    Icon {
      anchors.centerIn: parent
      path: root.controller.history.entries.length === 0 ? Clip.icons.clip : Clip.icons.search
      size: 22
      color: Theme.muted
    }
  }

  Item {
    width: 1
    height: 4
  }

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    width: Math.min(implicitWidth, 520)
    text: root.controller.history.failed ? "Clipboard history isn’t running" : root.controller.empty.title
    font.pixelSize: Style.font.subheading
    font.weight: Style.weight.semibold
  }

  Paragraph {
    anchors.horizontalCenter: parent.horizontalCenter
    width: 360
    horizontalAlignment: Text.AlignHCenter
    text: root.controller.history.failed ? "Install cliphist and start it with wl-paste --watch cliphist store." : root.controller.empty.body
    color: Theme.muted
  }
}
