import QtQuick
import Quickshell.Widgets
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Row {
  id: root

  property var weather: null
  property var media: null
  property int waiting: 0

  readonly property var weatherIcons: ({
    clear: Icons.sun, partly: Icons.cloudSun, night: Icons.moon, "night-cloud": Icons.cloud,
    cloud: Icons.cloud, fog: Icons.fog, rain: Icons.rain, snow: Icons.snow, storm: Icons.storm
  })
  readonly property bool weatherShown: !!weather && !!weather.report && isFinite(weather.report.temperature)
  readonly property bool songShown: !!media && media.hasMedia && String(media.title || "") !== ""

  spacing: Style.space.lg

  LockChip {
    visible: root.weatherShown

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: root.weatherShown ? root.weatherIcons[root.weather.kind] || Icons.cloud : Icons.cloud
      size: 17
      color: Theme.text
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.weatherShown ? `${Math.round(root.weather.report.temperature)}°` : ""
      font.pixelSize: Style.font.title
      font.weight: Style.weight.semibold
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      visible: text !== ""
      text: root.weatherShown ? String(root.weather.condition || "") : ""
      color: Theme.muted
      font.pixelSize: Style.font.title
    }
  }

  LockChip {
    visible: root.songShown

    ClippingRectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: Style.size.tileMini
      height: Style.size.tileMini
      radius: Style.radius.tileMini
      color: Theme.selection

      Image {
        id: art
        anchors.fill: parent
        source: root.songShown ? root.media.artUrl : ""
        sourceSize: Qt.size(48, 48)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
      }

      Icon {
        anchors.centerIn: parent
        visible: art.status !== Image.Ready
        path: Icons.music
        size: 12
        color: Theme.light ? Theme.accent : Theme.alpha(Theme.white, 0.75)
      }
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, 260)
      text: root.songShown ? root.media.title : ""
      font.pixelSize: Style.font.title
      font.weight: Style.weight.medium
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, 180)
      visible: text !== ""
      text: root.songShown ? root.media.artist : ""
      color: Theme.muted
      font.pixelSize: Style.font.title
    }

    Item {
      anchors.verticalCenter: parent.verticalCenter
      width: 22
      height: 22

      Icon {
        anchors.centerIn: parent
        size: 14
        filled: true
        color: Theme.text
        body: root.songShown && root.media.isPlaying
          ? '<rect x="6" y="4.5" width="4" height="15" rx="1"/><rect x="14" y="4.5" width="4" height="15" rx="1"/>'
          : '<path d="M7 4.5v15l12-7.5z"/>'
      }

      MouseArea {
        anchors.fill: parent
        anchors.margins: -6
        cursorShape: Qt.PointingHandCursor
        onClicked: root.media.playPause()
      }
    }
  }

  LockChip {
    visible: root.waiting > 0

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.bell
      size: 16
      color: Theme.text
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: `${root.waiting}`
      font.pixelSize: Style.font.title
      font.weight: Style.weight.semibold
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.waiting === 1 ? "notification" : "notifications"
      color: Theme.muted
      font.pixelSize: Style.font.title
    }
  }
}
