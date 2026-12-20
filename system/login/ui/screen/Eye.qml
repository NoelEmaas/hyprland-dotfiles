import QtQuick
import QtQuick.Shapes

Item {
  id: eye

  property color color
  property color cutout
  property bool crossed

  readonly property real unit: height / 64

  width: 96 * unit

  Shape {
    anchors.fill: parent

    ShapePath {
      strokeColor: eye.color
      strokeWidth: 8 * eye.unit
      fillColor: "transparent"
      startX: 4 * eye.unit
      startY: 32 * eye.unit

      PathQuad { x: 92 * eye.unit; y: 32 * eye.unit; controlX: 48 * eye.unit; controlY: -14 * eye.unit }
      PathQuad { x: 4 * eye.unit; y: 32 * eye.unit; controlX: 48 * eye.unit; controlY: 78 * eye.unit }
    }
  }

  Rectangle {
    anchors.centerIn: parent
    width: 26 * eye.unit
    height: width
    radius: width / 2
    color: eye.color
  }

  Shape {
    anchors.fill: parent
    visible: eye.crossed

    EyeSlash {
      color: eye.cutout
      thickness: 20 * eye.unit
      unit: eye.unit
    }

    EyeSlash {
      color: eye.color
      thickness: 8 * eye.unit
      unit: eye.unit
    }
  }
}
