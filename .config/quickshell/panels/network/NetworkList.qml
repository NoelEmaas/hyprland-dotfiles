import QtQuick
import QtQuick.Controls
import qs.core
import qs.ui
import "../../services/network/Network.js" as Net

Column {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property var rows: store.rows

  function reveal() {
    const index = rows.findIndex(row => controller.rowStop(row) === controller.cursor.at)
    if (index >= 0)
      list.positionViewAtIndex(index, ListView.Contain)
  }

  width: parent ? parent.width : 0
  spacing: Style.space.md

  ScanHeader {
    title: root.rows.length > 0 ? Net.sectionTitle(root.rows, 0) : "Networks"
    note: "Scanning"
    searching: root.store.scanning
  }

  EmptyNote {
    visible: root.rows.length === 0
    text: !root.store.wifiEnabled ? "Wi-Fi is off" : root.store.scanning ? "Looking for networks…" : "No networks found"
  }

  ListView {
    id: list
    visible: root.rows.length > 0
    width: parent.width
    height: Math.min(contentHeight, 264)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    model: root.rows

    ScrollBar.vertical: ScrollBar {
      policy: ScrollBar.AsNeeded
    }

    delegate: Column {
      id: entry

      required property var modelData
      required property int index

      readonly property string title: Net.sectionTitle(root.rows, index)

      width: ListView.view.width
      spacing: Style.space.md
      topPadding: index > 0 && title !== "" ? 16 : 0

      SectionLabel {
        visible: entry.index > 0 && entry.title !== ""
        text: entry.title
      }

      NetworkRow {
        width: parent.width
        controller: root.controller
        row: entry.modelData
        first: entry.index === 0 || entry.title !== ""
        last: entry.index === root.rows.length - 1 || Net.sectionTitle(root.rows, entry.index + 1) !== ""
        onHeightChanged: if (prompting) Qt.callLater(() => list.positionViewAtIndex(entry.index, ListView.Contain))
      }
    }
  }

  Connections {
    target: root.controller.cursor

    function onAtChanged() {
      root.reveal()
    }
  }
}
