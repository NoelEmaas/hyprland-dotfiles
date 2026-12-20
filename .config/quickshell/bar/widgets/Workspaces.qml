import QtQuick
import Quickshell
import qs.core
import qs.services.system
import qs.ui
import ".."
import "peek"

BarItem {
  id: root

  readonly property int minimum: Settings.values.workspaces || 5
  readonly property var screen: QsWindow.window ? QsWindow.window.screen : null
  readonly property var monitor: screen ? Compositor.monitorFor(screen) : Compositor.focusedMonitor
  readonly property string monitorName: monitor ? monitor.name : ""
  readonly property int activeId: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : -1
  readonly property bool primary: {
    const monitors = Compositor.monitors.values
    return monitors.length === 0 || monitor === null || Math.min(...monitors.map(each => each.id)) === monitor.id
  }
  readonly property var workspaces: Compositor.workspaces.values.filter(workspace => workspace.id > 0)
  readonly property var ids: {
    const mine = workspaces.filter(workspace => workspace.monitor && workspace.monitor.name === monitorName).map(workspace => workspace.id)
    const elsewhere = workspaces.filter(workspace => workspace.monitor && workspace.monitor.name !== monitorName).map(workspace => workspace.id)
    const reserved = primary ? Array.from({ length: minimum }, (_, index) => index + 1).filter(id => !elsewhere.includes(id)) : []
    return [...new Set([...reserved, ...mine, activeId].filter(id => id > 0))].sort((a, b) => a - b)
  }
  property real wheel: 0
  property int peekId: -1
  property bool peekOpen: false
  property real peekX: 0
  property real peekReach: 400

  function workspaceOf(id) {
    return workspaces.find(workspace => workspace.id === id) || null
  }

  function focus(id) {
    Compositor.dispatch(`hl.dsp.focus({ workspace = "${id}" })`)
  }

  function scroll(delta) {
    wheel += delta
    if (Math.abs(wheel) < 120)
      return
    const step = wheel > 0 ? -1 : 1
    wheel = 0
    const index = ids.indexOf(activeId)
    const next = ids[Math.max(0, Math.min(ids.length - 1, index + step))]
    if (index >= 0 && next !== activeId)
      focus(next)
  }

  function dotHovered(id, current, hovered, item) {
    if (hovered && !current) {
      closePeek.stop()
      peekX = item.mapToItem(null, item.width / 2, 0).x
      peekReach = Math.max(peekX, dots.mapToItem(null, dots.width, 0).x)
      peekId = id
      if (!peekOpen)
        openPeek.restart()
    } else if (hovered) {
      hidePeek()
    } else if (peekId === id) {
      openPeek.stop()
      closePeek.restart()
    }
  }

  function hidePeek() {
    openPeek.stop()
    closePeek.stop()
    peekOpen = false
  }

  implicitWidth: tile.width

  Timer {
    id: openPeek
    interval: 250
    onTriggered: root.peekOpen = root.peekId > 0
  }

  Timer {
    id: closePeek
    interval: 140
    onTriggered: {
      root.peekOpen = false
      root.peekId = -1
    }
  }

  Connections {
    target: root.monitor

    function onActiveWorkspaceChanged() {
      root.hidePeek()
    }
  }

  WorkspacePeek {
    screen: root.screen
    monitor: root.monitor
    workspaceId: root.peekId
    opened: root.peekOpen
    anchorX: root.peekX
    reachX: root.peekReach
  }

  Tile {
    id: tile
    anchors.verticalCenter: parent.verticalCenter
    width: dots.implicitWidth + 16

    WheelHandler {
      onWheel: event => root.scroll(event.angleDelta.y || event.angleDelta.x)
    }

    Row {
      id: dots
      anchors.centerIn: parent

      Repeater {
        model: root.ids

        Item {
          id: dot

          required property int modelData

          readonly property var workspace: root.workspaceOf(modelData)
          readonly property bool shown: modelData === root.activeId
          readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
          readonly property bool urgent: workspace !== null && workspace.urgent === true

          width: pill.width + 8
          height: Style.size.tile

          Rectangle {
            anchors.centerIn: parent
            width: 22
            height: 22
            radius: 7
            color: "transparent"

            Hover {
              hot: mouse.containsMouse && !dot.shown
            }
          }

          Rectangle {
            id: pill
            anchors.centerIn: parent
            width: dot.shown ? 28 : 10
            height: 10
            radius: 5
            scale: mouse.pressed ? 0.9 : 1
            color: dot.shown ? Theme.accent
              : dot.urgent ? Theme.red
              : dot.occupied ? (mouse.containsMouse ? Theme.text : Theme.muted)
              : mouse.containsMouse ? Theme.faint : Theme.tint(0.14)

            Behavior on width {
              NumberAnimation { duration: Style.duration(320); easing.type: Easing.OutBack; easing.overshoot: 1.1 }
            }

            Behavior on color {
              ColorAnimation { duration: Style.duration(Style.motion.medium) }
            }
          }

          MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: root.dotHovered(dot.modelData, dot.shown, containsMouse, dot)
            onClicked: {
              root.hidePeek()
              if (!dot.shown)
                root.focus(dot.modelData)
            }
          }
        }
      }
    }
  }
}
