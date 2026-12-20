import QtQuick
import qs.core

Rectangle {
  id: root

  default property alias content: row.data

  readonly property LockGlass glass: LockGlass {}

  implicitWidth: row.implicitWidth + 32
  implicitHeight: 38
  radius: 19
  color: glass.frosted(0.5)
  border.width: 1
  border.color: Theme.tint(0.08)

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 9
  }
}
