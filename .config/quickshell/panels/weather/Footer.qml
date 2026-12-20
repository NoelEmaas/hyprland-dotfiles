import QtQuick
import qs.core
import qs.ui
import qs.services.weather

Item {
  id: root

  property var report: null
  property real now: Date.now()

  readonly property string sunsetIcon: "M3 19h18M7 15a5 5 0 0 1 10 0M12 4v5M5.6 8.6l1.4 1.4M18.4 8.6 17 10"
  readonly property string refreshIcon: "M20 11a8 8 0 0 0-14.9-3M4 4v4h4M4 13a8 8 0 0 0 14.9 3M20 20v-4h-4"
  readonly property string updated: {
    if (!report)
      return ""
    const minutes = Math.max(0, Math.round((now - report.updatedAt) / 60000))
    return minutes < 1 ? "Updated just now" : `Updated ${minutes} min ago`
  }

  height: 26

  Timer {
    interval: 30000
    repeat: true
    running: root.visible
    triggeredOnStart: true
    onTriggered: root.now = Date.now()
  }

  Row {
    anchors.left: parent.left
    anchors.leftMargin: 2
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.sm

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      size: 13
      strokeWidth: 1.75
      color: Theme.faint
      path: root.sunsetIcon
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: [
        root.report && root.report.sunrise ? `↑ ${root.report.sunrise}` : "",
        root.report && root.report.sunset ? `↓ ${root.report.sunset}` : "",
        root.updated
      ].filter(part => part !== "").join("  ·  ")
      color: Theme.faint
      font.pixelSize: Style.font.small
      font.features: { "tnum": 1 }
    }
  }

  Rectangle {
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    width: 26
    height: 26
    radius: 8
    color: refresh.containsMouse ? Theme.hover : "transparent"
    border.width: 1
    border.color: Theme.tint(refresh.containsMouse ? 0.10 : 0.06)

    Icon {
      anchors.centerIn: parent
      size: 13
      strokeWidth: 1.9
      color: refresh.containsMouse ? Theme.text : Theme.muted
      path: root.refreshIcon
    }

    MouseArea {
      id: refresh
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: WeatherSource.refresh(true)
    }
  }
}
