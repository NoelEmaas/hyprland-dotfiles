import QtQuick
import qs.core
import qs.ui

StepBox {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property string choice: store.status.start_on || "this-pc"

  height: 58

  Row {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.lg

    StepBadge {
      anchors.verticalCenter: parent.verticalCenter
      number: "4"
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: "Play starts on"
      font.weight: Style.weight.semibold
    }
  }

  Row {
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xs

    Repeater {
      model: [{ id: "this-pc", label: "This PC" }, { id: "last", label: "Where I last played" }, { id: "ask", label: "Ask each time" }]

      Item {
        id: option

        required property var modelData

        readonly property bool chosen: root.choice === modelData.id

        width: caption.implicitWidth + 20
        height: 30

        RaisedTile {
          visible: option.chosen
          anchors.fill: parent
          radius: 9
        }

        Label {
          id: caption
          anchors.centerIn: parent
          text: option.modelData.label
          font.weight: Style.weight.medium
          color: option.chosen ? Theme.text : Theme.muted
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: root.store.setStartOn(option.modelData.id)
        }
      }
    }
  }
}
