import QtQuick
import QtQuick.Shapes

ShapePath {
  id: slash

  property color color
  property real thickness
  property real unit

  strokeColor: color
  strokeWidth: thickness
  fillColor: "transparent"
  capStyle: ShapePath.RoundCap
  startX: 16 * unit
  startY: 60 * unit

  PathLine { x: 80 * slash.unit; y: 4 * slash.unit }
}
