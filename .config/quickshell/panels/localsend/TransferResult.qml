import QtQuick
import qs.core
import qs.ui
import "LocalSend.js" as LocalSend

Item {
  id: root

  property Controller controller: null
  property var transfer: null
  property bool good: false
  property color tone: Theme.green

  function play() {
    mark.play()
  }

  visible: opacity > 0.01

  Behavior on opacity {
    NumberAnimation { duration: Style.duration(Style.motion.slow); easing.type: Easing.OutCubic }
  }

  ResultMark {
    id: mark
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    good: root.good
    tone: root.tone
  }

  Column {
    anchors.left: mark.right
    anchors.leftMargin: Style.space.xl
    anchors.right: totalSize.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxs

    Label {
      width: parent.width
      font.weight: Style.weight.medium
      text: LocalSend.resultTitle(root.transfer)
    }

    Label {
      width: parent.width
      font.pixelSize: Style.font.body
      color: Theme.muted
      text: LocalSend.resultDetail(root.transfer, root.controller.store.destination)
    }
  }

  Label {
    id: totalSize
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    font.pixelSize: Style.font.body
    color: Theme.muted
    text: root.transfer && root.transfer.total && root.good ? LocalSend.human(root.transfer.total) : ""
  }
}
