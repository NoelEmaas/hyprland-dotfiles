import QtQuick
import QtQuick.Effects
import qs.core
import qs.ui
import qs.services.weather
import "../../services/weather/Weather.js" as Weather

Card {
  id: root

  property var report: null

  readonly property var palette: Weather.tileFor(WeatherSource.kind)
  readonly property string pin: "M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11zM12 8a2 2 0 1 0 0 4 2 2 0 0 0 0-4z"
  readonly property string feelsLike: report && isFinite(report.feelsLike) ? ` · feels like ${Weather.degrees(report.feelsLike)}` : ""

  height: 132

  Rectangle {
    anchors.fill: parent
    anchors.margins: 1
    radius: root.radius - 1
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0.35; color: "transparent" }
      GradientStop { position: 1; color: Theme.alpha(root.palette.top, 0.16) }
    }
  }

  Column {
    x: 16
    y: 14
    width: parent.width - 120
    spacing: Style.space.xxs

    Row {
      spacing: 5

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        size: 13
        strokeWidth: 1.75
        color: Theme.muted
        path: root.pin
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: WeatherSource.place !== "" ? WeatherSource.place : "Here"
        color: Theme.muted
        font.pixelSize: Style.font.body
      }
    }

    Row {
      spacing: Style.space.xxs

      Label {
        text: root.report ? Math.round(root.report.temperature) : "--"
        font.pixelSize: 52
        font.weight: Style.weight.light
        font.letterSpacing: -2
        font.features: { "tnum": 1 }
      }

      Label {
        y: 10
        text: root.report && root.report.imperial ? "°F" : "°C"
        color: Theme.muted
        font.pixelSize: Style.font.heading
      }
    }

    Label {
      width: parent.width
      text: root.report ? WeatherSource.condition + root.feelsLike : ""
      font.features: { "tnum": 1 }
    }
  }

  Item {
    anchors.right: parent.right
    anchors.rightMargin: 16
    anchors.verticalCenter: parent.verticalCenter
    width: 68
    height: 68

    RectangularShadow {
      anchors.fill: parent
      radius: 18
      blur: 26
      offset: Qt.vector2d(0, 6)
      color: Theme.alpha(root.palette.bottom, 0.35)
    }

    SkyTile {
      anchors.fill: parent
      radius: 18
      kind: WeatherSource.kind
      iconSize: 30
      iconStroke: 1.9
      lit: true
      border.width: 1
      border.color: Theme.alpha(Theme.white, 0.18)
    }
  }
}
