import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../services"

// While a bar panel is open, nothing but the bar and that panel takes the
// pointer: this covers the whole monitor, holed out over the two of them, and
// a click anywhere else only closes the panel -- it never reaches the window
// underneath. The keyboard is already the panel's (BarPopup's exclusive
// focus), so between them the panel is modal until Escape, q or a click
// outside lets go.
//
// One per monitor, so a click on another screen is caught too. Drawn in
// nothing: it is an input region, not a dimmer -- it shares the Top layer
// with the bar and the panels, and whether it stacks above or below them is
// up to the compositor, which only the holes are immune to.
PanelWindow {
  id: root

  readonly property var panel: Panels.owner
  readonly property bool panelHere: root.panel !== null && root.panel.screen === root.screen

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  visible: root.panel !== null

  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "quickshell:scrim"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  mask: Region {
    item: catcher

    Region {
      item: barHole
      intersection: Intersection.Subtract
    }

    Region {
      item: panelHole
      intersection: Intersection.Subtract
    }
  }

  // The bar's rounded body, where Bar.qml puts it. Its transparent margin
  // stays covered: the bar lets clicks there fall through, and through to
  // the windows is exactly what this is here to stop.
  Item {
    id: barHole

    x: Theme.barMargin
    y: Theme.barMargin
    width: root.width - Theme.barMargin * 2
    height: Theme.barHeight
  }

  // The panel's full extent rather than its drawer's: it is open, and the
  // drawer is only ever on its way to that size.
  Item {
    id: panelHole

    x: root.panelHere ? root.panel.margins.left : 0
    y: root.panelHere ? root.panel.margins.top : 0
    width: root.panelHere ? root.panel.implicitWidth : 0
    height: root.panelHere ? root.panel.extendedHeight : 0
  }

  MouseArea {
    id: catcher

    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.AllButtons
    onPressed: Panels.close()
    // Taken, not passed on: a scroll over a window would otherwise scroll it.
    onWheel: event => event.accepted = true
  }
}
