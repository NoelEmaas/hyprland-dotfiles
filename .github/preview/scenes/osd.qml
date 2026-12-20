import QtQuick
import qs.core
import qs.preview
import qs.services.osd

Shot {
  settle: 1400

  OsdCard {
    id: card
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 72 + Style.space.edge * 2 - (Osd.open ? 0 : 18)
    opacity: Osd.open ? 1 : 0
    scale: Osd.open ? 1 : 0.96
    key: Osd.key
    hasProgress: Osd.hasProgress
    level: Osd.level
    message: Osd.text
    animate: Osd.open

    Behavior on anchors.bottomMargin {
      NumberAnimation { duration: Style.duration(260); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
    }

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic }
    }

    Behavior on scale {
      NumberAnimation { duration: Style.duration(240); easing.type: Easing.OutCubic }
    }
  }

  Connections {
    target: Osd

    function onArrived() {
      card.pulse()
    }
  }

  Timer {
    interval: 400
    running: true
    onTriggered: Osd.present("volume", true, 0.62, "62", 6000)
  }
}
