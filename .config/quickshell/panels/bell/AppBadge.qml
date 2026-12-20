import QtQuick
import qs.core
import qs.ui
import "Bell.js" as Bell

Rectangle {
  id: root

  property var entry: ({})
  property color ink: Theme.text

  width: 34
  height: 34
  radius: 10
  color: Theme.tint(0.05)
  border.width: 1
  border.color: Theme.tint(0.06)

  Rectangle {
    anchors.fill: parent
    anchors.margins: 1
    radius: 9
    gradient: Gradient {
      GradientStop { position: 0; color: Theme.tint(0.06) }
      GradientStop { position: 1; color: "transparent" }
    }
  }

  AppIcon {
    anchors.centerIn: parent
    appId: root.entry.app || ""
    name: Bell.appName(root.entry)
    iconName: root.entry.appIcon || ""
    size: 16
    color: root.ink
  }
}
