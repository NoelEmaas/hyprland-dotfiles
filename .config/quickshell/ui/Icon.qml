import QtQuick
import QtQuick.Window
import qs.core

Item {
  id: root

  property string path: ""
  property string body: ""
  property color color: Theme.text
  property real size: 15
  property real strokeWidth: 1.8
  property bool filled: false

  readonly property string paint: filled
    ? `fill="${Theme.hex(color)}" fill-opacity="${color.a}" stroke="none"`
    : `fill="none" stroke="${Theme.hex(color)}" stroke-opacity="${color.a}" stroke-width="${strokeWidth}" stroke-linecap="round" stroke-linejoin="round"`
  readonly property string svg: `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" ${paint}>${body !== "" ? body : `<path d="${path}"/>`}</svg>`
  readonly property int pixels: Math.ceil(size * Screen.devicePixelRatio)

  implicitWidth: size
  implicitHeight: size

  Image {
    anchors.fill: parent
    visible: root.path !== "" || root.body !== ""
    source: visible ? "data:image/svg+xml;utf8," + encodeURIComponent(root.svg) : ""
    sourceSize: Qt.size(root.pixels, root.pixels)
    smooth: true
    cache: false
  }
}
