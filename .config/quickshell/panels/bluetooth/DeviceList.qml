import QtQuick
import QtQuick.Controls
import qs.core
import qs.ui

Column {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property var entries: [
    ...controller.knownRows.map(row => ({ row, section: "known" })),
    ...controller.nearbyRows.map(row => ({ row, section: "nearby" }))
  ]
  readonly property bool waiting: store.discovering && controller.nearbyRows.length === 0

  function opensSection(index) {
    return index === 0 || entries[index - 1].section !== entries[index].section
  }

  function closesSection(index) {
    return index === entries.length - 1 || entries[index + 1].section !== entries[index].section
  }

  function reveal() {
    const index = entries.findIndex(entry => controller.rowStop(entry.row) === controller.cursor.at)
    if (index >= 0)
      list.positionViewAtIndex(index, ListView.Contain)
  }

  width: parent ? parent.width : 0
  spacing: Style.space.md

  ListView {
    id: list
    visible: root.entries.length > 0
    width: parent.width
    height: Math.min(contentHeight, 400)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    model: root.entries

    ScrollBar.vertical: ScrollBar {
      policy: ScrollBar.AsNeeded
    }

    delegate: Column {
      id: entry

      required property var modelData
      required property int index

      readonly property bool opens: root.opensSection(index)

      width: ListView.view.width
      spacing: Style.space.md
      topPadding: index > 0 && opens ? 16 : 0

      ScanHeader {
        visible: entry.opens
        title: entry.modelData.section === "known" ? "Paired" : "Available"
        note: "Searching"
        searching: entry.modelData.section === "nearby" && root.store.discovering
      }

      DeviceItem {
        width: parent.width
        controller: root.controller
        row: entry.modelData.row
        first: entry.opens
        last: root.closesSection(entry.index)
      }
    }
  }

  Column {
    visible: root.waiting
    width: parent.width
    spacing: Style.space.md
    topPadding: list.visible ? 8 : 0

    ScanHeader {
      title: "Available"
      note: "Searching"
      searching: true
    }

    EmptyNote {
      text: "Scanning for devices…"
    }
  }

  Connections {
    target: root.controller.cursor

    function onAtChanged() {
      root.reveal()
    }
  }
}
