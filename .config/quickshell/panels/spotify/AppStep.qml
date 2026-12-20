import QtQuick
import Quickshell
import qs.core
import qs.ui

StepBox {
  id: root

  property Controller controller: null

  readonly property var status: controller.store.status
  readonly property string redirect: status.redirect || ""

  height: column.implicitHeight + 28

  Column {
    id: column
    x: 14
    y: 14
    width: parent.width - 28
    spacing: Style.space.lg

    Row {
      spacing: Style.space.lg

      StepBadge {
        number: "1"
        done: !!root.status.client_id
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: "Make a Spotify app for this panel"
        font.weight: Style.weight.semibold
      }
    }

    Paragraph {
      width: parent.width
      lineHeight: 1.25
      color: Theme.muted
      text: "On Spotify’s developer site choose Create app: any name, tick Web API, and add this Redirect URI. Then copy its Client ID into step 2."
    }

    Row {
      spacing: Style.space.md

      Rectangle {
        width: uri.implicitWidth + 20
        height: 30
        radius: Style.radius.control
        color: root.controller.fieldColor
        border.width: 1
        border.color: Theme.tint(0.09)

        Label {
          id: uri
          anchors.centerIn: parent
          text: root.redirect
          font.family: Theme.mono
          font.pixelSize: Style.font.body
        }
      }

      PillButton {
        primary: false
        height: 30
        label: "Copy"
        onClicked: {
          Quickshell.execDetached(["wl-copy", "--", root.redirect])
          root.controller.store.setupError = ""
          copied.restart()
        }
      }

      PillButton {
        primary: false
        height: 30
        label: "Open developer site"
        onClicked: Quickshell.execDetached(["xdg-open", root.status.dashboard || "https://developer.spotify.com/dashboard"])
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        visible: copied.running
        text: "Copied"
        font.pixelSize: Style.font.body
        color: Theme.green
      }

      Timer {
        id: copied
        interval: 1400
      }
    }
  }
}
