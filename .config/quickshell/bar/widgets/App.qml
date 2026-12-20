import QtQuick
import Quickshell
import qs.core
import qs.services.system
import qs.ui
import ".."

BarItem {
  id: root

  readonly property var toplevel: Compositor.activeWindow
  readonly property string appId: toplevel ? String(toplevel.appId || "") : ""
  readonly property var entry: appId !== "" ? DesktopEntries.heuristicLookup(appId) : null
  readonly property string appName: entry && entry.name ? String(entry.name) : prettify(appId)
  readonly property string title: withoutAppName(toplevel ? String(toplevel.title || "") : "")

  function prettify(id) {
    const last = String(id || "").split(".").pop()
    return last.charAt(0).toUpperCase() + last.slice(1)
  }

  function withoutAppName(text) {
    for (const separator of [" - ", " — ", " – "]) {
      const suffix = separator + appName
      if (text.length > suffix.length && text.endsWith(suffix))
        return text.slice(0, -suffix.length)
    }
    return text === appName ? "" : text
  }

  visible: appId !== ""
  implicitWidth: appId !== "" ? tile.width : 0

  Tile {
    id: tile
    anchors.verticalCenter: parent.verticalCenter
    width: row.implicitWidth + 20
    hot: mouse.containsMouse

    Row {
      id: row
      x: 8
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.md

      AppIcon {
        anchors.verticalCenter: parent.verticalCenter
        appId: root.appId
        name: root.appName
        iconName: root.entry && root.entry.icon ? String(root.entry.icon) : ""
        size: 18
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: root.appName
        font.weight: Style.weight.semibold
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.NoButton
      onEntered: if (root.bar && root.title !== "") root.bar.showTooltip(tile, root.title)
      onExited: if (root.bar) root.bar.hideTooltip(tile)
    }
  }
}
