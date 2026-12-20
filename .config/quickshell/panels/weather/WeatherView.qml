import QtQuick
import qs.core
import qs.ui
import qs.services.weather

Item {
  id: root

  property bool playing: false

  readonly property var report: WeatherSource.report
  readonly property color rainColor: Theme.blue

  function focusKeys() {
    keys.forceActiveFocus()
  }

  implicitHeight: column.implicitHeight

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => {
      event.accepted = event.text.toLowerCase() === "r"
      if (event.accepted)
        WeatherSource.refresh(true)
    }
  }

  Stagger {
    target: column
    play: root.playing
    distance: 8
    fade: false
  }

  Column {
    id: column
    width: parent.width
    spacing: Style.space.xxl

    Hero {
      width: parent.width
      report: root.report
    }

    HourStrip {
      visible: root.report !== null && root.report.hours.length > 0
      width: parent.width
      hours: root.report ? root.report.hours : []
      rainColor: root.rainColor
    }

    DayRow {
      visible: root.report !== null && root.report.days.length > 0
      width: parent.width
      days: root.report ? root.report.days.slice(0, 5) : []
      rainColor: root.rainColor
    }

    AirRow {
      width: parent.width
      report: root.report
    }

    Footer {
      width: parent.width
      report: root.report
    }
  }
}
