import QtQuick
import qs.core
import qs.ui
import "Github.js" as Github

Item {
  id: root

  property Controller controller: null

  readonly property var repo: controller.repo

  visible: !controller.picking
  width: parent.width
  height: visible ? 48 : 0

  Row {
    x: root.controller.side
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: 2
    spacing: Style.space.xs

    Repeater {
      model: root.controller.tabs

      Item {
        id: tab

        required property var modelData

        readonly property bool active: root.controller.tab === modelData.id

        height: Style.size.tab
        width: label.implicitWidth + 24

        RaisedTile {
          visible: tab.active
          anchors.fill: parent
          radius: Style.radius.tab
          hot: mouse.containsMouse
        }

        Row {
          id: label
          anchors.centerIn: parent
          spacing: Style.space.sm

          Label {
            text: tab.modelData.label
            font.weight: Style.weight.medium
            color: tab.active || mouse.containsMouse ? Theme.text : Theme.muted
          }

          Label {
            text: String(Github.tabCount(root.repo, tab.modelData.id))
            font.pixelSize: Style.font.body
            color: Theme.faint
          }
        }

        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.controller.showTab(tab.modelData.id)
        }
      }
    }
  }

  Label {
    anchors.right: parent.right
    anchors.rightMargin: root.controller.side + 4
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: 2
    font.pixelSize: Style.font.body
    color: Theme.faint
    text: root.repo ? "updated " + Github.ago(root.repo.at * 1000, root.controller.now) : ""
  }
}
