import QtQuick
import qs.core
import qs.ui
import "Clipboard.js" as Clip

Item {
  id: root

  property Controller controller: null

  readonly property var row: controller.current
  readonly property string body: !row ? "" : row.kind === "file" ? row.paths.join("\n") : controller.history.fullId === row.id && controller.history.fullText !== "" ? controller.history.fullText : row.preview
  readonly property var facts: {
    if (!row)
      return []
    const list = [{ label: "Kind", value: Clip.kindNames[row.kind] }]
    if (row.image)
      list.push({ label: "Size", value: `${row.image.width} × ${row.image.height} · ${row.image.size}` })
    else if (row.kind === "file")
      list.push({ label: "Files", value: String(row.paths.length) })
    else
      list.push({ label: "Size", value: `${body.length} characters · ${body.split("\n").length} lines` })
    if (row.app !== "")
      list.push({ label: "Copied from", value: row.app })
    if (row.at > 0)
      list.push({ label: "When", value: Clip.when(row.at, controller.now) })
    return list
  }

  Rectangle {
    id: well
    width: parent.width
    height: parent.height - factList.height - 14
    radius: Style.radius.card
    color: Theme.light ? Theme.group : Theme.inset
    border.width: 1
    border.color: Theme.tint(0.06)
    clip: true

    Flickable {
      id: scroller
      anchors.fill: parent
      anchors.margins: Style.space.xxl
      visible: root.row !== null && root.row.kind !== "image" && root.row.kind !== "color"
      contentHeight: reading.implicitHeight
      boundsBehavior: Flickable.StopAtBounds
      clip: true

      Text {
        id: reading
        width: scroller.width
        textFormat: Text.PlainText
        wrapMode: Text.WrapAnywhere
        text: root.body
        color: Theme.text
        font.family: root.row && (root.row.kind === "code" || root.row.kind === "file") ? Theme.mono : Theme.font
        font.pixelSize: root.row && root.row.kind === "code" ? Style.font.body : Style.font.text
        lineHeight: 1.15
      }
    }

    Image {
      anchors.fill: parent
      anchors.margins: Style.space.xl
      visible: root.row !== null && root.row.kind === "image"
      source: visible && root.controller.history.ready[root.row.cache] ? `file://${root.row.cache}?v=${root.controller.history.thumbRevision}` : ""
      fillMode: Image.PreserveAspectFit
      asynchronous: true
      sourceSize: Qt.size(width * 2, height * 2)
    }

    Column {
      anchors.centerIn: parent
      visible: root.row !== null && root.row.kind === "color"
      spacing: Style.space.xl

      Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 96
        height: 96
        radius: 22
        color: root.row && root.row.kind === "color" ? root.row.preview.trim() : "transparent"
        border.width: 1
        border.color: Theme.tint(0.12)
      }

      Label {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.row ? root.row.preview.trim() : ""
        font.family: Theme.mono
      }
    }
  }

  Column {
    id: factList
    anchors.bottom: parent.bottom
    width: parent.width
    spacing: Style.space.xs

    Repeater {
      model: root.facts

      Item {
        required property var modelData

        width: factList.width
        height: 18

        Label {
          text: parent.modelData.label
          color: Theme.faint
          font.pixelSize: Style.font.body
        }

        Label {
          anchors.right: parent.right
          width: Math.min(implicitWidth, parent.width - 100)
          horizontalAlignment: Text.AlignRight
          text: parent.modelData.value
          color: Theme.muted
          font.pixelSize: Style.font.body
        }
      }
    }
  }
}
