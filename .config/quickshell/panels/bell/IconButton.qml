import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string path: ""
  property string tip: ""
  property bool lit: false
  property bool usable: true

  readonly property bool hot: mouse.containsMouse

  signal triggered()

  width: 30
  height: 30
  radius: 9
  color: lit ? Theme.alpha(Theme.accent, hot ? 0.26 : 0.18) : hot ? Theme.tint(0.07) : "transparent"
  border.width: 1
  border.color: lit ? Theme.alpha(Theme.accent, 0.55) : Theme.tint(hot ? 0.14 : 0.09)
  opacity: usable ? 1 : 0.45

  Icon {
    anchors.centerIn: parent
    size: 14
    strokeWidth: 2
    color: root.lit ? Theme.accent : root.hot ? Theme.text : Theme.muted
    path: root.path
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: if (root.usable) root.triggered()
  }

  Rectangle {
    visible: root.hot && root.tip !== ""
    anchors.top: parent.bottom
    anchors.topMargin: Style.space.sm
    anchors.right: parent.right
    width: tipLabel.implicitWidth + 16
    height: 24
    radius: Style.radius.chip
    z: 20
    color: Theme.raised
    border.width: 1
    border.color: Theme.tint(0.09)

    Label {
      id: tipLabel
      anchors.centerIn: parent
      text: root.tip
      font.pixelSize: Style.font.small
    }
  }
}
