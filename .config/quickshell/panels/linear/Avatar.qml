import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property var person: null
  property bool assigned: false
  property real size: 18

  readonly property string source: person && person.photo ? "file://" + person.photo : ""

  width: size
  height: size

  Canvas {
    id: photo

    property bool ready: false

    function load() {
      ready = false
      if (root.source === "")
        return
      if (isImageLoaded(root.source))
        show()
      else
        loadImage(root.source)
    }

    function show() {
      ready = !isImageError(root.source)
      requestPaint()
    }

    anchors.fill: parent
    visible: ready
    renderStrategy: Canvas.Cooperative
    Component.onCompleted: load()
    onImageLoaded: if (root.source !== "" && isImageLoaded(root.source)) show()
    onPaint: {
      const context = getContext("2d")
      context.reset()
      if (!ready)
        return
      context.beginPath()
      context.arc(width / 2, height / 2, width / 2, 0, Math.PI * 2)
      context.closePath()
      context.clip()
      context.drawImage(root.source, 0, 0, width, height)
    }

    Connections {
      target: root
      function onSourceChanged() { photo.load() }
    }
  }

  Rectangle {
    visible: !photo.visible
    anchors.fill: parent
    radius: width / 2
    color: root.assigned ? Theme.tint(0.1) : "transparent"
    border.width: root.assigned ? 0 : 1
    border.color: Theme.tint(0.22)

    Icon {
      anchors.centerIn: parent
      size: root.size * 0.62
      strokeWidth: 2
      path: Icons.person
      color: root.assigned ? Theme.muted : Theme.faint
    }
  }
}
