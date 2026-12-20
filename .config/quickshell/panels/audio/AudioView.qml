import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons
import "../../services/audio/Audio.js" as Audio

Item {
  id: root

  property var mixer: null
  property Controller controller: null
  property bool playing: false

  function focusKeys() {
    keys.forceActiveFocus()
  }

  function scrollToTop() {
    flick.contentY = 0
  }

  function reveal(item, toTop) {
    const room = Math.max(0, flick.contentHeight - flick.height)
    if (room <= 24 || toTop) {
      flick.contentY = 0
      return
    }
    const top = item.mapToItem(column, 0, 0).y
    const bottom = top + item.height
    if (top < flick.contentY + 6)
      flick.contentY = Math.max(0, top - 6)
    else if (bottom > flick.contentY + flick.height - 6)
      flick.contentY = Math.min(room, bottom + 6 - flick.height)
  }

  implicitHeight: column.implicitHeight

  Connections {
    target: root.controller

    function onScrollTopRequested() {
      root.scrollToTop()
    }

    function onRevealRequested(item, toTop) {
      root.reveal(item, toTop)
    }
  }

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Flickable {
    id: flick
    anchors.fill: parent
    contentHeight: column.implicitHeight
    interactive: contentHeight > height
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    Column {
      id: column
      width: flick.width
      spacing: Style.space.section

      Header {
        mixer: root.mixer
        controller: root.controller
      }

      Section {
        title: "Output"
        visible: root.mixer.hasOutput || root.mixer.sinkRows.length > 0

        VolumeRow {
          controller: root.controller
          iconPath: root.mixer.outputMuted ? Icons.speakerMute : Icons.speaker
          value: root.mixer.outputVolume
          muted: root.mixer.outputMuted
          usable: !!root.mixer.sink
          roundBottom: root.mixer.sinkRows.length === 0
          hasCursor: root.controller.has("output", -1)
          onMoved: next => root.mixer.setOutputVolume(next)
          onRightClicked: root.mixer.toggleOutputMute()
          onHovered: root.controller.point("output", -1)
        }

        Repeater {
          model: root.mixer.sinkRows

          DeviceRow {
            id: sinkRow

            required property var modelData
            required property int index

            readonly property var node: root.mixer.nodeFor(modelData)
            readonly property var info: Audio.deviceInfo(node, false)

            width: parent.width
            iconPath: info.icon
            name: Audio.nodeLabel(node)
            note: info.note
            active: !!(root.mixer.sink && node && root.mixer.sink.id === node.id)
            last: index === root.mixer.sinkRows.length - 1
            hasCursor: root.controller.has("output", index)
            onHasCursorChanged: if (hasCursor) root.controller.reveal(sinkRow)
            onHovered: root.controller.point("output", index)
            onClicked: root.mixer.useSink(node)
          }
        }
      }

      Section {
        title: "Input"
        visible: root.mixer.sourceRows.length > 0 || !!root.mixer.source

        MeterRow {
          visible: !!root.mixer.source
          mixer: root.mixer
          controller: root.controller
          live: root.playing
          roundBottom: root.mixer.sourceRows.length === 0
          hasCursor: root.controller.has("input", -1)
          onHovered: root.controller.point("input", -1)
        }

        Repeater {
          model: root.mixer.sourceRows

          DeviceRow {
            id: sourceRow

            required property var modelData
            required property int index

            readonly property var node: root.mixer.nodeFor(modelData)
            readonly property var info: Audio.deviceInfo(node, true)

            width: parent.width
            iconPath: info.icon
            name: Audio.nodeLabel(node)
            note: info.note
            divided: index > 0 || !!root.mixer.source
            active: !!(root.mixer.source && node && root.mixer.source.id === node.id)
            last: index === root.mixer.sourceRows.length - 1
            hasCursor: root.controller.has("input", index)
            onHasCursorChanged: if (hasCursor) root.controller.reveal(sourceRow)
            onHovered: root.controller.point("input", index)
            onClicked: root.mixer.useSource(node)
          }
        }
      }

      Section {
        title: "Apps"
        visible: root.mixer.streamRows.length > 0

        Repeater {
          model: root.mixer.streamRows

          StreamRow {
            required property var modelData
            required property int index

            mixer: root.mixer
            controller: root.controller
            node: root.mixer.nodeFor(modelData)
            first: index === 0
            last: index === root.mixer.streamRows.length - 1
            hasCursor: root.controller.has("streams", index)
            onHovered: root.controller.point("streams", index)
          }
        }
      }
    }
  }

  Stagger {
    target: column
    play: root.playing
    fade: false
    distance: 8
  }
}
