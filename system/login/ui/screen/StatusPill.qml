import QtQuick
import qs.core
import qs.session
import "Icons.js" as Icons

Pill {
  id: pill

  required property Layouts layouts
  required property var battery

  readonly property bool hasLayouts: layouts.count > 1
  property color tint: Theme.muted

  signal layoutClicked()

  visible: battery.present || hasLayouts
  width: row.implicitWidth + 28

  ColorAnimation {
    id: flash
    target: pill
    property: "tint"
    from: Theme.accent
    to: Theme.muted
    duration: 450
    easing.type: Easing.OutQuad
  }

  Connections {
    target: pill.layouts
    function onIndexChanged() {
      flash.restart()
    }
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: Style.space.lg

    Glyph {
      anchors.verticalCenter: parent.verticalCenter
      visible: pill.hasLayouts
      path: Icons.keyboard
      color: pill.tint
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      visible: pill.hasLayouts
      text: pill.layouts.label
      color: pill.tint
      font.weight: Style.weight.semibold
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      visible: pill.hasLayouts && pill.battery.present
      width: 1
      height: 14
      color: Theme.tint(0.12)
    }

    BatteryGauge {
      anchors.verticalCenter: parent.verticalCenter
      visible: pill.battery.present
      level: pill.battery.level
      charging: pill.battery.charging
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      visible: pill.battery.present
      text: `${Math.round(pill.battery.level)}%`
      color: Theme.muted
      font.weight: Style.weight.medium
    }
  }

  MouseArea {
    anchors.fill: parent
    enabled: pill.hasLayouts
    onClicked: pill.layoutClicked()
  }
}
