import QtQuick
import qs.session

Item {
  id: view

  required property var login
  property var battery: Battery {}

  Backdrop {
    id: backdrop
    anchors.fill: parent
  }

  PointerWatch {
    anchors.fill: parent
    onFirstMove: view.login.showPointer()
  }

  DateClock {
    anchors.horizontalCenter: parent.horizontalCenter
    y: Math.round(parent.height * 0.106)
    backdrop: backdrop.image
  }

  Account {
    anchors.horizontalCenter: parent.horizontalCenter
    y: Math.round(parent.height * 0.678)
    login: view.login
  }

  StatusPill {
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    anchors.margins: 32
    layouts: view.login.layouts
    battery: view.battery
    onLayoutClicked: view.login.nextLayout()
  }

  PowerButtons {
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: 32
  }

  KeyInput {
    login: view.login
  }
}
