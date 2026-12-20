import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  required property var toast
  property string iconSource: ""
  property real radius: Style.radius.toast - 1

  readonly property real needWidth: 14 + 14 + 8 + probe.implicitWidth + 8 + tail.width + 6

  opacity: toast.contentOpacity

  Rectangle {
    anchors.fill: parent
    topLeftRadius: root.radius
    topRightRadius: root.radius
    color: Theme.tint(0.045)
  }

  Rectangle {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.bottom
    height: 1
    color: Theme.tint(0.07)
  }

  Image {
    id: icon
    readonly property bool has: status === Image.Ready && source != ""
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    width: has ? 14 : 0
    height: 14
    visible: has
    source: root.iconSource
    sourceSize: Qt.size(28, 28)
    fillMode: Image.PreserveAspectFit
    asynchronous: true
  }

  Text {
    id: probe
    visible: false
    text: name.text
    textFormat: Text.PlainText
    font: name.font
  }

  Label {
    id: name
    anchors.left: icon.right
    anchors.leftMargin: icon.has ? 8 : 0
    anchors.right: tail.left
    anchors.rightMargin: Style.space.md
    anchors.verticalCenter: parent.verticalCenter
    text: root.toast.sourceName
    color: root.toast.failure ? Theme.red : Theme.text
    font.pixelSize: Style.font.body
    font.weight: Style.weight.semibold
  }

  Row {
    id: tail
    anchors.right: parent.right
    anchors.rightMargin: Style.space.sm
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.md

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.toast.stays
      path: "M12 17v5M8 3h8l-1 6 3 3H6l3-3z"
      size: 11
      strokeWidth: 2
      color: Theme.faint
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: text !== ""
      text: root.toast.ageText
      textFormat: Text.PlainText
      color: Theme.faint
      font.family: Theme.font
      font.pixelSize: Style.font.small
    }

    CloseMark {
      anchors.verticalCenter: parent.verticalCenter
      toast: root.toast
    }
  }
}
