import QtQuick
import qs.core
import qs.ui
import "Profile.js" as Profile

Item {
  id: root

  property var system: null

  height: 58

  Row {
    x: 8
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xl

    Avatar {
      anchors.verticalCenter: parent.verticalCenter
      size: 40
      initial: root.system.userName.charAt(0).toUpperCase() || "?"
    }

    Column {
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xxs

      Label {
        text: root.system.userName
        font.pixelSize: Style.font.title
        font.weight: Style.weight.semibold
      }

      Label {
        text: (root.system.hostName !== "" ? `${root.system.hostName} · ` : "") + Profile.upFor(root.system.uptimeSeconds)
        color: Theme.muted
        font.pixelSize: Style.font.body
        font.features: { "tnum": 1 }
      }
    }
  }
}
