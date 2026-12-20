import QtQuick
import qs.core

Column {
  id: account

  required property var login

  spacing: Style.space.xxl

  Avatar {
    anchors.horizontalCenter: parent.horizontalCenter
    user: account.login.user
  }

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    text: account.login.user
    font.pixelSize: 18
    font.weight: Style.weight.semibold
  }

  Item {
    width: 1
    height: 8
  }

  PasswordField {
    anchors.horizontalCenter: parent.horizontalCenter
    password: account.login.password
    checking: account.login.checking
    onSubmitted: account.login.submit()
  }

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    text: "Press Enter to sign in"
    color: Theme.alpha(Theme.text, 0.45)
    font.pixelSize: Style.font.body
  }
}
