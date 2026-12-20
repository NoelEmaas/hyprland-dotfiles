import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null

  readonly property string previousIcon: "M15 6l-6 6 6 6"
  readonly property string nextIcon: "M9 6l6 6-6 6"

  height: 40

  NavButton {
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    iconPath: root.previousIcon
    tipText: "Previous month"
    onClicked: root.controller.moveMonth(-1)
  }

  Column {
    anchors.centerIn: parent
    width: parent.width - 88
    spacing: Style.space.xxs

    Label {
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      text: root.controller.monthTitle
      font.pixelSize: Style.font.heading
      font.weight: Style.weight.semibold
    }

    Label {
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      text: root.controller.viewingCurrentMonth
        ? `${root.controller.locale.dayName(root.controller.today.getDay(), Locale.LongFormat)} · week ${root.controller.currentWeek}`
        : "Back to today"
      color: root.controller.viewingCurrentMonth ? Theme.muted : home.containsMouse ? Theme.text : Theme.accent
      font.pixelSize: Style.font.body
      font.features: { "tnum": 1 }

      MouseArea {
        id: home
        anchors.centerIn: parent
        width: parent.contentWidth + 12
        height: parent.height + 6
        enabled: !root.controller.viewingCurrentMonth
        hoverEnabled: enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.controller.goToToday()
      }
    }
  }

  NavButton {
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    iconPath: root.nextIcon
    tipText: "Next month"
    onClicked: root.controller.moveMonth(1)
  }
}
