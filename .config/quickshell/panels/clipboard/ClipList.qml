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
      sourceComponent: modelData.header ? sectionRow : entryRow

      Component {
        id: sectionRow

        Item {
          height: 32

          SectionLabel {
            x: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 7
            text: slot.modelData.label
          }
        }
      }

      Component {
        id: entryRow

        ClipRow {
          row: slot.modelData
          current: root.controller.cursor === slot.index
          query: root.needle
          revision: root.controller.history.thumbRevision
          ready: root.controller.history.ready
          onHovered: root.controller.moveTo(slot.index)
          onChosen: root.controller.paste(slot.index)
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
}
