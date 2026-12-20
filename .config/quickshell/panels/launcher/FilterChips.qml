import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null

  width: parent ? parent.width : 0
  height: 40

  SectionLabel {
    x: 22
    anchors.verticalCenter: parent.verticalCenter
    text: `${root.controller.bySection.apps.length} installed`
  }

  Row {
    anchors.right: parent.right
    anchors.rightMargin: 20
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.sm

    Repeater {
      model: root.controller.chips

      Rectangle {
        id: chip

        required property var modelData
        readonly property bool active: root.controller.appFilter === modelData.id

        width: caption.implicitWidth + 22
        height: 26
        radius: 13
        color: active ? Theme.alpha(Theme.accent, 0.16) : mouse.containsMouse ? Theme.hover : "transparent"
        border.width: 1
        border.color: active ? Theme.alpha(Theme.accent, 0.4) : Theme.tint(0.08)

        Label {
          id: caption
          anchors.centerIn: parent
          text: chip.modelData.label
          color: chip.active ? Theme.accent : Theme.muted
          font.pixelSize: Style.font.body
          font.weight: Style.weight.medium
        }

        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.controller.setFilter(chip.modelData.id)
        }
      }
    }
  }
}
