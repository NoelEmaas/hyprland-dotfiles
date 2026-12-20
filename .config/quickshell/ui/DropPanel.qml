import QtQuick
import qs.core

OverlayWindow {
  id: root

  property string name: ""
  property Item anchorItem: null
  property real contentWidth: 320
  property real padding: 16
  property bool opened: false
  property bool yielding: false
  default property Component content

  readonly property real contentHeight: loader.item ? loader.item.implicitHeight : 0
  readonly property bool shown: opened || hideAnimation.running
  readonly property string screenName: screen ? screen.name : ""
  readonly property alias card: body.card

  signal aboutToOpen(var options)
  signal dismissed()

  function open(options) {
    opened = true
    aboutToOpen(options || {})
    hideAnimation.stop()
    showAnimation.restart()
  }

  function close() {
    if (!opened)
      return
    showAnimation.stop()
    hideAnimation.restart()
    opened = false
    yielding = false
    Panels.closed(root)
    dismissed()
  }

  function toggle() {
    Panels.toggle(name, { screen: screenName })
  }

  function anchorCenter() {
    if (!anchorItem)
      return width / 2
    return anchorItem.mapToGlobal(anchorItem.width / 2, 0).x - (screen ? screen.x : 0)
  }

  Component.onCompleted: if (name !== "") Panels.register(name, root)
  Component.onDestruction: if (name !== "") Panels.unregister(name, root)

  visible: shown
  belowBar: true
  namespace: "panel-" + name
  focused: opened && !yielding
  maskItem: yielding ? body.card : null

  NumberAnimation {
    id: showAnimation
    target: body
    property: "enter"
    to: 1
    duration: Style.duration(Style.motion.medium)
    easing.type: Easing.Bezier
    easing.bezierCurve: Style.easeOut
  }

  NumberAnimation {
    id: hideAnimation
    target: body
    property: "enter"
    to: 0
    duration: Style.duration(Style.motion.fast)
    easing.type: Easing.OutCubic
  }

  DropCard {
    id: body
    anchors.fill: parent
    enter: 0
    anchorX: root.shown ? root.anchorCenter() : width / 2
    contentWidth: root.contentWidth
    contentHeight: root.contentHeight
    padding: root.padding
    onOutsideClicked: root.close()
    Keys.onEscapePressed: root.close()
    focus: true

    Loader {
      id: loader
      anchors.fill: parent
      active: root.shown
      sourceComponent: root.content
    }
  }
}
