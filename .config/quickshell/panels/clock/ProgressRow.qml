import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  property string tipText: ""
  property real progress: 0

  signal doubleTapped()

  width: parent ? parent.width : 0
  height: Style.size.row

  TapHandler {
    onDoubleTapped: root.doubleTapped()
  }

  HoverHandler {
    id: hover
  }

  Label {
    id: name
    x: 14
    width: 44
    anchors.verticalCenter: parent.verticalCenter
    text: root.label
    font.weight: Style.weight.medium
    font.features: { "tnum": 1 }
  }

  Stripes {
    anchors.left: name.right
    anchors.leftMargin: Style.space.lg
    anchors.right: percent.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    height: 8
    radius: 3
    progress: root.progress
  }

  Label {
    id: percent
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    width: 36
    horizontalAlignment: Text.AlignRight
    text: `${Math.round(root.progress * 100)}%`
    color: Theme.muted
    font.pixelSize: Style.font.body
    font.features: { "tnum": 1 }
  }

  Tip {
    text: root.tipText
    shown: hover.hovered
    above: true
  }
}
