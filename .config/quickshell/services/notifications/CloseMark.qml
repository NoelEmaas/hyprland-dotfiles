import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  required property var toast

  readonly property bool hot: toast.pointerOver(root)

  implicitWidth: 24
  implicitHeight: 24

  Rectangle {
    anchors.fill: parent
    radius: Style.radius.chip
    color: Theme.tint(root.hot ? 0.10 : 0)

    Behavior on color {
      ColorAnimation { duration: root.toast.fade }
    }
  }

  Icon {
    anchors.centerIn: parent
    path: "M7 7l10 10M17 7L7 17"
    size: 11
    strokeWidth: 2.2
    color: root.hot ? Theme.text : Theme.faint
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.toast.dismissed()
  }
}
