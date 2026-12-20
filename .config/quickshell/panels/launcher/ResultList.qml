import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null

  readonly property string needle: controller.query.trim().toLowerCase()

  ListView {
    id: list
    anchors.fill: parent
    anchors.topMargin: Style.space.xs
    clip: true
    model: root.controller.rows
    currentIndex: root.controller.cursor
    highlightFollowsCurrentItem: false
    boundsBehavior: Flickable.StopAtBounds
    onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
    footer: Item { width: 1; height: 8 }

    delegate: Loader {
      id: slot

      required property var modelData
      required property int index

      width: ListView.view.width
      sourceComponent: modelData.kind === "header" ? headerRow
        : modelData.top ? topRow
        : modelData.kind === "bind" ? bindRow
        : plainRow

      Component {
        id: headerRow
        HeaderRow { row: slot.modelData }
      }

      Component {
        id: topRow
        TopRow {
          row: root.controller.variant(slot.modelData)
          current: root.controller.cursor === slot.index
          onChosen: root.controller.activate(slot.index)
        }
      }

      Component {
        id: bindRow
        BindRow {
          row: slot.modelData
          current: root.controller.cursor === slot.index
        }
      }

      Component {
        id: plainRow
        ResultRow {
          row: root.controller.variant(slot.modelData)
          current: root.controller.cursor === slot.index
          query: root.needle
          onChosen: root.controller.activate(slot.index)
        }
      }
    }

    EdgeFade {
      view: list
    }

    EdgeFade {
      view: list
      atBottom: true
    }
  }

  Column {
    anchors.centerIn: parent
    visible: root.controller.rows.length === 0
    spacing: Style.space.sm

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.needle !== "" ? "Nothing matches" : root.controller.scope === "keybindings" ? "No keybindings with descriptions" : "Nothing here yet"
      font.weight: Style.weight.medium
    }

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.needle !== "" ? "Try fewer letters, or Tab to another section." : ""
      color: Theme.muted
      font.pixelSize: Style.font.body
    }
  }
}
