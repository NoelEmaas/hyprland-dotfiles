import QtQuick
import qs.core
import qs.ui

Label {
  property real level: 0
  property bool known: true

  width: 34
  horizontalAlignment: Text.AlignRight
  text: known ? `${Math.round(level * 100)}%` : "–"
  font.weight: Style.weight.medium
  font.features: { "tnum": 1 }
}
