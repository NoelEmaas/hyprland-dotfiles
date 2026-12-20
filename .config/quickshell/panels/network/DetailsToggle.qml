import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Rectangle {
  id: root

  property Controller controller: null

  readonly property bool hasCursor: controller.cursor.on("details")
  readonly property color ink: mouse.containsMouse ? Theme.text : Theme.muted

  height: 34
  radius: Style.radius.control
  color: Theme.tint(mouse.containsMouse || hasCursor ? 0.06 : 0.03)
  border.width: 1
  border.color: hasCursor ? Theme.accent : Theme.tint(mouse.containsMouse ? 0.1 : 0.07)

  Behavior on color {
    ColorAnimation { duration: Style.duration(Style.motion.fast) }
  }

  Row {
    anchors.centerIn: parent
    spacing: Style.space.sm

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.controller.showDetails ? "Fewer details" : "More details"
      color: root.ink
      font.pixelSize: Style.font.body
      font.weight: Style.weight.medium
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.chevron
      size: 13
      strokeWidth: 2
      color: root.ink
      rotation: root.controller.showDetails ? -90 : 90

      Behavior on rotation {
        NumberAnimation { duration: Style.duration(Style.motion.slow); easing.type: Easing.OutCubic }
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onContainsMouseChanged: if (containsMouse) root.controller.cursor.point("details")
    onClicked: root.controller.toggleDetails()
  }
}
