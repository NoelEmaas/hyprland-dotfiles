import QtQuick
import Quickshell
import qs.core
import qs.ui
import ".."
import "wing"
import qs.services.weather
import qs.panels.weather
import "../../services/weather/Weather.js" as Weather

BarItem {
  id: root

  readonly property var screen: QsWindow.window ? QsWindow.window.screen : null
  readonly property bool landscape: screen === null || screen.width >= screen.height
  readonly property var report: WeatherSource.report
  readonly property string range: report && isFinite(report.high) && isFinite(report.low)
    ? `H${Math.round(report.high)} L${Math.round(report.low)}` : ""

  visible: landscape
  implicitWidth: landscape ? 220 : 0

  HoverOpen {
    id: opener
    panel: panel
    hovered: wing.hovered
  }

  Wing {
    id: wing
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    visible: WeatherSource.ready
    title: root.report ? `${Weather.degrees(root.report.temperature)} ${WeatherSource.condition}`.trim() : ""
    subtitle: [WeatherSource.place, root.range].filter(part => part !== "").join(" · ")
    rollKey: title
    panelOpen: panel.opened
    pinned: panel.opened && !opener.hoverMode
    onPressed: button => {
      if (button === Qt.LeftButton && !opener.claimPress())
        panel.toggle()
    }

    SkyTile {
      anchors.fill: parent
      kind: WeatherSource.kind
      radius: Style.radius.tileMini
      iconSize: 13
      iconStroke: 2.2
    }
  }

  Item {
    id: cardAnchor
    anchors.left: wing.left
    anchors.leftMargin: -8
    width: panel.contentWidth + panel.padding * 2
    height: 1
  }

  WeatherPanel {
    id: panel
    screen: root.screen
    anchorItem: cardAnchor
  }
}
