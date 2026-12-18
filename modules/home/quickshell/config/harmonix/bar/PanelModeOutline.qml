import QtQuick
import QtQuick.Shapes
import "../theme"
import "../services"

// A ring around the bar body while Hyprland's panel mode is on, drawn as the
// active window's border is: primary into tertiary, the gradient turning
// round the whole time. It sits outside the body, as Hyprland's border sits
// outside a window, so it covers nothing in the bar.
//
// One filled path of two rounded rectangles with the odd-even rule, not a
// stroke: a ShapePath's stroke takes only a flat colour, its fill a gradient.
Shape {
  id: root

  readonly property int thickness: Theme.barOutlineWidth
  // Degrees. Starts where Hyprland's col.active_border angle does.
  property real angle: 45

  // Half the gradient's length along `angle`: far enough that the two ends
  // land on the box's outermost points in that direction, as Hyprland's do.
  readonly property real _radians: root.angle * Math.PI / 180
  readonly property real _reach: (Math.abs(root.width * Math.cos(root._radians))
    + Math.abs(root.height * Math.sin(root._radians))) / 2

  opacity: PanelMode.active ? 1 : 0
  visible: root.opacity > 0
  preferredRendererType: Shape.CurveRenderer

  Behavior on opacity {
    NumberAnimation { duration: Theme.animFast }
  }

  NumberAnimation on angle {
    from: 45
    to: 405
    duration: Theme.barOutlineTurn
    loops: Animation.Infinite
    running: root.visible
  }

  ShapePath {
    strokeWidth: -1
    fillRule: ShapePath.OddEvenFill
    fillGradient: LinearGradient {
      x1: root.width / 2 - Math.cos(root._radians) * root._reach
      y1: root.height / 2 - Math.sin(root._radians) * root._reach
      x2: root.width / 2 + Math.cos(root._radians) * root._reach
      y2: root.height / 2 + Math.sin(root._radians) * root._reach

      GradientStop { position: 0; color: Colors.accent }
      GradientStop { position: 1; color: Colors.tertiary }
    }

    PathRectangle {
      width: root.width
      height: root.height
      radius: Theme.barRadius + root.thickness
    }

    PathRectangle {
      x: root.thickness
      y: root.thickness
      width: root.width - root.thickness * 2
      height: root.height - root.thickness * 2
      radius: Theme.barRadius
    }
  }
}
