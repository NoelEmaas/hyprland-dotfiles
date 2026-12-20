import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons
import "../../services/weather/Weather.js" as Weather

Card {
  id: root

  property var report: null

  readonly property real cellWidth: width / 3
  readonly property string windIcon: "M3 8h10a3 3 0 1 0-3-3M3 12h15a3 3 0 1 1-3 3M3 16h7"
  readonly property string dropIcon: "M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z"

  function shown(value, suffix) {
    return report && isFinite(value) ? `${Math.round(value)}${suffix}` : "--"
  }

  height: 58
  radius: Style.radius.card

  Row {
    anchors.fill: parent

    AirCell {
      width: root.cellWidth
      height: parent.height
      iconPath: root.windIcon
      value: root.shown(root.report ? root.report.wind : NaN, root.report && root.report.imperial ? " mph" : " km/h")
      caption: `${root.report ? Weather.compass(root.report.windDirection) : ""} wind`.trim()
    }

    AirCell {
      width: root.cellWidth
      height: parent.height
      divided: true
      iconPath: root.dropIcon
      value: root.shown(root.report ? root.report.humidity : NaN, "%")
      caption: "humidity"
    }

    AirCell {
      width: root.cellWidth
      height: parent.height
      divided: true
      iconPath: Icons.sun
      value: root.shown(root.report ? root.report.uv : NaN, "")
      caption: "UV index"
    }
  }
}
