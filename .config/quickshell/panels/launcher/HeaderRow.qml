import QtQuick
import qs.core
import qs.ui

Item {
  property var row: null

  height: 34

  SectionLabel {
    x: 22
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Style.space.md
    text: parent.row ? parent.row.label : ""
  }
}
