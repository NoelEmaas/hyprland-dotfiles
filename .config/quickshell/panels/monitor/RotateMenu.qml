import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var choices: ["Normal", "90°", "180°", "270°"]

  anchors.fill: parent
  visible: controller.rotating

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onPressed: root.controller.closeRotate()
  }

  Rectangle {
    id: menu
    width: 184
    height: column.implicitHeight + 8
    x: Math.max(0, Math.min(root.controller.rotateX, root.width - width))
    y: Math.max(0, Math.min(root.controller.rotateY, root.height - height))
    radius: 10
    color: Theme.raised
    border.width: 1
    border.color: Theme.border

    Column {
      id: column
      x: 4
      y: 4
      width: menu.width - 8

      Repeater {
        model: root.choices

        Item {
          id: choice

          required property string modelData
          required property int index

          readonly property bool checked: root.controller.rotateTransform === index

          width: column.width
          height: Style.size.menuRow

          Rectangle {
            anchors.fill: parent
            radius: 6
            color: Theme.hover
            visible: root.controller.rotateIndex === choice.index
          }

          Label {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 44
            text: choice.modelData
            font.weight: choice.checked ? Style.weight.medium : Style.weight.regular
          }

          Icon {
            anchors.right: parent.right
            anchors.rightMargin: Style.space.lg
            anchors.verticalCenter: parent.verticalCenter
            visible: choice.checked
            size: 14
            strokeWidth: 2
            color: Theme.accent
            path: Icons.check
          }

          HoverHandler {
            onHoveredChanged: if (hovered) root.controller.hoverRotate(choice.index)
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.controller.rotate(choice.index)
          }
        }
      }
    }
  }
}
