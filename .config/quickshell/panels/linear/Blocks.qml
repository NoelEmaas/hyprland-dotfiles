import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Column {
  id: root

  property var blocks: []
  property var images: ({})

  signal imageWanted(string url)

  spacing: 9

  Repeater {
    model: root.blocks

    Item {
      id: block

      required property var modelData

      readonly property string kind: modelData.t
      readonly property bool isText: ["p", "h", "q"].includes(kind)

      width: root.width
      height: isText ? prose.implicitHeight + (kind === "h" ? 4 : 0)
        : kind === "li" ? item.implicitHeight
        : kind === "code" ? code.height
        : picture.height

      Paragraph {
        id: prose
        visible: block.isText
        y: block.kind === "h" ? 4 : 0
        x: block.kind === "q" ? 14 : 0
        width: parent.width - x
        text: block.isText ? block.modelData.text || "" : ""
        font.pixelSize: block.kind === "h" ? (block.modelData.level <= 1 ? Style.font.subheading : Style.font.title) : Style.font.text
        font.weight: block.kind === "h" ? Style.weight.semibold : Style.weight.regular
        color: block.kind === "q" ? Theme.muted : Theme.text

        Rectangle {
          visible: block.kind === "q"
          x: -14
          width: 2
          height: parent.height
          radius: 1
          color: Theme.tint(0.15)
        }
      }

      Row {
        id: item
        visible: block.kind === "li"
        x: (block.modelData.depth || 0) * 18
        width: parent.width - x
        spacing: Style.space.md

        Label {
          id: bullet
          width: Math.max(10, implicitWidth)
          text: block.modelData.mark || "•"
          color: Theme.faint
        }

        Paragraph {
          width: item.width - bullet.width - 8
          text: block.kind === "li" ? block.modelData.text : ""
        }
      }

      Rectangle {
        id: code
        visible: block.kind === "code"
        width: parent.width
        height: visible ? codeText.implicitHeight + 16 : 0
        radius: Style.radius.block
        color: Theme.light ? Theme.tint(0.04) : Theme.shade(0.35)
        border.width: 1
        border.color: Theme.edge

        Text {
          id: codeText
          x: 10
          y: 8
          width: parent.width - 20
          textFormat: Text.PlainText
          text: block.kind === "code" ? block.modelData.text : ""
          color: Theme.text
          font.family: Theme.mono
          font.pixelSize: Style.font.body
          wrapMode: Text.WrapAnywhere
        }
      }

      BlockImage {
        id: picture
        visible: block.kind === "img"
        width: parent.width
        url: block.kind === "img" ? block.modelData.url : ""
        alt: block.modelData.alt || ""
        images: root.images
        onWanted: url => root.imageWanted(url)
      }
    }
  }
}
