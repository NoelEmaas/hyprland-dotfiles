import QtQuick
import QtQuick.Effects

MultiEffect {
  property Item mask

  anchors.fill: parent
  maskEnabled: true
  maskSource: mask
  maskThresholdMin: 0.5
  maskSpreadAtMin: 0.08
}
