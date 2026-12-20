import QtQuick
import qs.core
import qs.ui
import "Github.js" as Github

Rectangle {
  id: root

  property Controller controller: null

  readonly property bool focused: controller.formFocus === "method"

  width: content.implicitWidth + 6
  height: 30
  radius: 9
  color: Theme.tint(0.035)
  border.width: 1
  border.color: focused ? Theme.alpha(Theme.accent, 0.6) : Theme.tint(0.07)

  Row {
    id: content
    x: 3
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxs

    Repeater {
      model: root.controller.repo ? root.controller.repo.methods : []

      Item {
        id: choice

        required property var modelData

        readonly property bool active: root.controller.method === modelData

        width: label.implicitWidth + 20
        height: 24

        RaisedTile {
          visible: choice.active
          anchors.fill: parent
          radius: 7
        }

        Label {
          id: label
          anchors.centerIn: parent
          text: Github.methodLabels[choice.modelData] || ""
          font.pixelSize: Style.font.body
          font.weight: Style.weight.medium
          color: choice.active ? Theme.text : Theme.muted
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: root.controller.pickMethod(choice.modelData)
        }
      }
    }
  }
}
