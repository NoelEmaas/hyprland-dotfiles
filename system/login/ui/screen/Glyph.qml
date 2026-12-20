import QtQuick
import QtQuick.Shapes

Item {
  id: glyph

  property string path: ""
  property color color: "white"
  property real size: 16
  property real stroke: 1.75

  width: size
  height: size

  Shape {
    width: 24
    height: 24
    scale: glyph.size / 24
    transformOrigin: Item.TopLeft
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeColor: glyph.color
      strokeWidth: glyph.stroke * 24 / glyph.size
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin

      PathSvg {
        path: glyph.path
      }
    }
  }
}
