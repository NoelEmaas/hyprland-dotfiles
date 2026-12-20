import QtQuick
import qs.core

Rectangle {
  default property alias rows: column.data
  property alias spacing: column.spacing

  radius: Style.radius.group
  color: Theme.group
  implicitHeight: column.implicitHeight

  Column {
    id: column
    width: parent.width
  }
}
