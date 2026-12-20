import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property string url: ""
  property string alt: ""
  property var images: ({})

  readonly property bool asked: url !== "" && images[url] !== undefined
  readonly property string path: asked ? images[url] : ""
  readonly property bool failed: (asked && path === "") || image.status === Image.Error
  readonly property bool waiting: image.status !== Image.Ready && !failed

  signal wanted(string url)

  height: !visible ? 0
    : image.status === Image.Ready ? Math.min(360, image.implicitHeight * Math.min(1, width / Math.max(1, image.implicitWidth)))
    : failed ? 44 : 160

  Component.onCompleted: if (url !== "" && !asked) wanted(url)

  Skeleton {
    visible: root.waiting
    anchors.fill: parent
    radius: Style.radius.block
  }

  Image {
    id: image
    width: Math.min(parent.width, implicitWidth)
    height: parent.height
    source: root.path !== "" ? "file://" + root.path : ""
    fillMode: Image.PreserveAspectFit
    horizontalAlignment: Image.AlignLeft
    asynchronous: true
    sourceSize.width: 1200
  }

  Rectangle {
    visible: root.failed
    anchors.fill: parent
    radius: Style.radius.block
    color: Theme.tint(0.03)
    border.width: 1
    border.color: Theme.edge

    Row {
      anchors.centerIn: parent
      spacing: Style.space.md

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        path: Icons.image
        size: 14
        color: Theme.faint
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: Style.font.body
        color: Theme.faint
        text: "Image couldn’t be loaded" + (root.alt !== "" ? " · " + root.alt : "")
      }
    }
  }
}
