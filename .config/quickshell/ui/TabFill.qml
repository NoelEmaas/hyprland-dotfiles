import QtQuick
import QtQuick.Shapes

Shape {
  id: root

  property var points: []
  property color fill: "transparent"

  preferredRendererType: Shape.CurveRenderer

  ShapePath {
    fillColor: root.fill
    strokeColor: "transparent"

    PathPolyline {
      path: root.points
    }
  }
}
