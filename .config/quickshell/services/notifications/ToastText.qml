import QtQuick
import qs.core
import qs.ui
import "Security.js" as Security

Column {
  id: root

  required property var toast

  readonly property var row: toast.row
  readonly property real markGap: 7
  readonly property real naturalWidth: probe.implicitWidth + 1
    + (mark.visible ? mark.width + markGap : 0)
    + (toast.showSource ? 0 : side.width + 8)
  readonly property real block: headline.height + (toast.hasBody ? spacing + body.height : 0)
  readonly property real restingBlock: headline.height + (toast.hasBody ? spacing + body.restHeight : 0)

  spacing: 3

  Item {
    id: headline
    width: parent.width
    height: root.toast.showSource ? title.implicitHeight : Math.max(title.implicitHeight, side.height)
    opacity: root.toast.contentOpacity

    Text {
      id: title
      y: root.toast.showSource ? 0 : Math.round((headline.height - implicitHeight) / 2)
      width: Math.max(1, parent.width - (root.toast.showSource ? 0 : side.width + 8) - (mark.visible ? mark.width + root.markGap : 0))
      text: root.toast.redacted ? "Verification notification" : String(root.row.summary || "")
      textFormat: Text.PlainText
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: Style.font.title
      font.weight: Style.weight.semibold
      wrapMode: Text.Wrap
      maximumLineCount: root.toast.bodyOpen ? 8 : 3
      elide: Text.ElideRight
    }

    Text {
      id: probe
      visible: false
      text: title.text
      textFormat: Text.PlainText
      font: title.font
    }

    Icon {
      id: mark
      visible: String(root.row.code || "") !== ""
      anchors.verticalCenter: title.verticalCenter
      x: Math.min(title.implicitWidth, title.width) + root.markGap
      path: "M15.5 7.5l3 3L22 7l-3-3M21 2l-9.6 9.6M11.4 11.6a5.5 5.5 0 1 1-7.8 7.8 5.5 5.5 0 0 1 7.8-7.8z"
      size: 13
      color: Theme.text
      opacity: 0.9
    }

    Row {
      id: side
      visible: !root.toast.showSource
      anchors.right: parent.right
      anchors.verticalCenter: title.verticalCenter
      spacing: Style.space.sm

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

  FontMetrics {
    id: metrics
    font.family: Theme.font
    font.pixelSize: Style.font.text
  }

  Text {
    id: body

    readonly property real restHeight: Math.ceil(Math.max(1, metrics.height) * Math.min(2, lineCount))

    width: parent.width
    visible: root.toast.hasBody
    opacity: root.toast.contentOpacity
    textFormat: Text.StyledText
    text: root.toast.redacted ? "Code hidden" : String(root.row.bodyRich || "")
    color: Theme.secondary
    linkColor: Theme.accent
    font.family: Theme.font
    font.pixelSize: Style.font.text
    wrapMode: Text.Wrap
    maximumLineCount: root.toast.bodyOpen ? 8 : 2
    elide: Text.ElideRight
    onLinkActivated: url => {
      root.toast.linkOpened()
      Security.openExternalUrl(url)
    }
  }
}
