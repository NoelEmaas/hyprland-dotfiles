import QtQuick
import QtQuick.Shapes
import qs.core

Shape {
  id: root

  property color color: Theme.accent

  width: 18
  height: 18
  preferredRendererType: Shape.CurveRenderer

  ShapePath {
    strokeColor: Theme.tint(0.15)
    strokeWidth: 2.4
    fillColor: "transparent"

    PathAngleArc { centerX: 9; centerY: 9; radiusX: 7.5; radiusY: 7.5; startAngle: 0; sweepAngle: 360 }
  }

  ShapePath {
    strokeColor: root.color
    strokeWidth: 2.4
    fillColor: "transparent"
    capStyle: ShapePath.RoundCap

    PathAngleArc { centerX: 9; centerY: 9; radiusX: 7.5; radiusY: 7.5; startAngle: -90; sweepAngle: 90 }
  }

  RotationAnimator on rotation {
    running: root.visible && Settings.animations
    from: 0
    to: 360
    duration: 900
    loops: Animation.Infinite
  }
}
