import QtQuick
import Quickshell
import qs.core
import qs.ui
import ".."
import qs.panels.clock

BarItem {
  id: root

  readonly property var settings: Settings.values.clock || ({})
  readonly property bool compact: settings.compact === true
  readonly property var screen: QsWindow.window ? QsWindow.window.screen : null
  readonly property bool portrait: screen !== null && screen.height > screen.width
  readonly property date now: clock.date
  readonly property bool panelOpen: panel.opened
  readonly property bool pinned: panelOpen && !opener.hoverMode

  visible: !portrait
  implicitWidth: portrait ? 0 : face.width

  WallClock {
    id: clock
  }

  HoverOpen {
    id: opener
    panel: panel
    hovered: mouse.containsMouse
  }

  Item {
    id: face
    anchors.verticalCenter: parent.verticalCenter
    width: Math.round(line.implicitWidth + (root.compact ? 30 : 20))
    height: root.compact ? 34 : Style.size.tile

    Tile {
      visible: !root.compact
      anchors.fill: parent
    }

    Rectangle {
      visible: root.compact
      anchors.fill: parent
      radius: 11
      color: Theme.group
      border.width: 1
      border.color: Theme.raised

      Rectangle {
        x: 3
        y: 3
        width: parent.width - 6
        height: parent.height - 7
        radius: 8
        color: Qt.tint(Theme.group, Theme.tint(0.075))

        Rectangle {
          x: 3
          width: parent.width - 6
          height: 1
          color: Theme.tint(0.07)
        }
      }
    }

    Hover {
      radius: root.compact ? 11 : Style.radius.bar
      hot: mouse.containsMouse || root.panelOpen
      strength: root.pinned ? 0.5 / 0.65 : 0.5
    }

    Row {
      id: line
      anchors.centerIn: parent
      anchors.verticalCenterOffset: root.compact ? -0.5 : 0
      spacing: Style.space.lg

      Label {
        id: time
        text: root.now.toLocaleString(Qt.locale(), root.compact ? "HH:mm" : "HH' : 'mm")
        font.pixelSize: Style.font.subheading
        font.weight: root.compact ? Style.weight.bold : Style.weight.semibold
        font.letterSpacing: 0.3
        font.features: { "tnum": 1 }
      }

      Label {
        visible: !root.compact
        anchors.baseline: time.baseline
        text: root.now.toLocaleString(Qt.locale(), "ddd d MMM")
        color: Theme.muted
        font.features: { "tnum": 1 }
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: {
        if (root.bar)
          root.bar.hideTooltip(face)
        if (!opener.claimPress())
          panel.toggle()
      }
      onEntered: if (root.bar && !root.panelOpen) root.bar.showTooltip(face, root.now.toLocaleDateString(Qt.locale(), Locale.LongFormat))
      onExited: if (root.bar) root.bar.hideTooltip(face)
    }
  }

  onPanelOpenChanged: if (panelOpen && bar) bar.hideTooltip(face)

  ClockPanel {
    id: panel
    screen: root.screen
    anchorItem: face
  }
}
