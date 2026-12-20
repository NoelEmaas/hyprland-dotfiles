import QtQuick
import Quickshell
import qs.core
import qs.services.wallpaper
import qs.services.media
import qs.services.notifications
import qs.services.weather

Item {
  id: root

  property real lockedAt: Date.now() / 1000
  property string passwordText: ""
  property bool authenticating: false
  property string failureMessage: ""
  property int failedAttempts: 0
  property bool inputEnabled: true
  property var weather: WeatherSource
  property var media: Media
  property int waiting: Notifications.entries.filter(entry => entry.ts > lockedAt).length
  property string userName: String(Quickshell.env("USER") || "")
  property string facePath: `${Paths.home}/.face`
  property string background: `file://${Paths.state}/theme/background?${lockedAt}`

  readonly property LockGlass glass: LockGlass {}

  signal passwordEdited(string text)
  signal submitted(string password)
  signal activity()

  Window.onActiveFocusItemChanged: Qt.callLater(() => {
    if (root.inputEnabled && !root.authenticating)
      field.focusInput()
  })

  Rectangle {
    anchors.fill: parent
    color: Theme.background
  }

  WallpaperImage {
    id: backdrop
    anchors.fill: parent
    source: root.background
    sourceSize: Qt.size(root.width, root.height)
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0; color: Theme.alpha(Theme.black, 0.62) }
      GradientStop { position: 0.38; color: Theme.alpha(Theme.black, 0.18) }
      GradientStop { position: 0.55; color: Theme.alpha(Theme.black, 0.18) }
      GradientStop { position: 1; color: Theme.alpha(Theme.black, 0.75) }
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: {
      root.activity()
      field.focusInput()
    }
    onPositionChanged: root.activity()
  }

  LockClock {
    id: clock
    anchors.horizontalCenter: parent.horizontalCenter
    y: Math.round(parent.height * 0.106)
    backdrop: backdrop
  }

  LockChips {
    anchors.horizontalCenter: parent.horizontalCenter
    y: clock.y + clock.height + 4
    weather: root.weather
    media: root.media
    waiting: root.waiting
  }

  Column {
    anchors.horizontalCenter: parent.horizontalCenter
    y: Math.round(parent.height * 0.678)
    spacing: Style.space.xxl

    LockAvatar {
      anchors.horizontalCenter: parent.horizontalCenter
      userName: root.userName
      facePath: root.facePath
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      textFormat: Text.PlainText
      text: root.userName
      color: root.glass.inkAt(1)
      font.family: Theme.font
      font.pixelSize: 18
      font.weight: Style.weight.semibold
    }

    Item {
      width: 1
      height: 8
    }

    PasswordField {
      id: field
      anchors.horizontalCenter: parent.horizontalCenter
      passwordText: root.passwordText
      authenticating: root.authenticating
      failureMessage: root.failureMessage
      failedAttempts: root.failedAttempts
      inputEnabled: root.inputEnabled
      onEdited: text => root.passwordEdited(text)
      onSubmitted: password => root.submitted(password)
      onActivity: root.activity()
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      textFormat: Text.PlainText
      text: "Press Enter to unlock"
      color: root.glass.inkAt(0.45)
      font.family: Theme.font
      font.pixelSize: Style.font.body
    }
  }

  LockStatus {
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    anchors.margins: 32
    active: root.visible
  }

  PowerButtons {
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: 32
    onActivity: root.activity()
  }
}
