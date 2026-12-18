import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../theme"
import "../components"

// One instance per monitor. The bar floats with a margin on every side, and
// its contents are grouped into islands so the three regions read apart.
PanelWindow {
  id: bar

  anchors {
    top: true
    left: true
    right: true
  }

  implicitHeight: Theme.barHeight + Theme.barMargin * 2
  color: "transparent"

  // Reserve only down to the bar's own bottom edge, not the full window.
  // Hyprland then adds its gaps_out below that, which -- since barMargin is
  // the same value -- leaves exactly as much room between the bar and the
  // windows as there is between the bar and the top of the screen.
  exclusionMode: ExclusionMode.Normal
  exclusiveZone: Theme.barMargin + Theme.barHeight

  // Only the bar body takes input; clicks in the transparent margin around it
  // fall through to whatever is underneath.
  mask: Region {
    item: body
  }

  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "quickshell:bar"

  // A ClippingRectangle rather than a Rectangle because the wave inside it
  // runs the full width: a plain Rectangle doesn't clip to its own radius,
  // so the wave would square off the bar's rounded ends.
  ClippingRectangle {
    id: body

    anchors.fill: parent
    anchors.margins: Theme.barMargin
    radius: Theme.barRadius
    color: Qt.alpha(Colors.bg0, Theme.barOpacity)

    // First child, so it is behind every pill in the bar.
    Wave {
      anchors.fill: parent
    }
  }

  PanelModeOutline {
    anchors.fill: body
    anchors.margins: -Theme.barOutlineWidth
  }

  RowLayout {
    id: leftRow

    anchors {
      left: parent.left
      leftMargin: Theme.barMargin + Theme.barEndPadding
      verticalCenter: parent.verticalCenter
    }
    spacing: Theme.groupSpacing

    BarGroup {
      id: launchGroup

      // First in the bar, because its panel is pinned to the bar's left end
      // and a dropdown reads as belonging to the pill above its own edge.
      Chat {}

      LauncherButton {}

      Workspaces {
        screen: bar.screen
      }
    }

    BarDivider {
      before: launchGroup
      after: focusGroup
    }

    BarGroup {
      id: focusGroup

      Pomodoro {}

      Translator {}
    }
  }

  RowLayout {
    anchors.centerIn: parent
    spacing: Theme.groupSpacing

    BarGroup {
      id: clockGroup

      Clock {}
    }
  }

  // This monitor's share of what makes an open panel modal -- see the file.
  PanelScrim {
    screen: bar.screen
  }

  // The one panel with no pill to drop from: it is opened by its keybind and
  // centres itself under the clock. A child of the window rather than of a
  // row, since it has no width to contribute -- it is here only so the panel
  // knows which monitor's bar it belongs to.
  Media {}

  RowLayout {
    id: rightRow

    anchors {
      right: parent.right
      rightMargin: Theme.barMargin + Theme.barEndPadding
      verticalCenter: parent.verticalCenter
    }
    spacing: Theme.groupSpacing

    BarGroup {
      id: trayGroup

      Tray {}
    }

    BarDivider {
      before: trayGroup
      after: resourceGroup
    }

    BarGroup {
      id: resourceGroup

      Cpu {}

      Ram {}

      Disk {}
    }

    BarDivider {
      before: resourceGroup
      after: toggleGroup
    }

    BarGroup {
      id: toggleGroup

      Brightness {}

      Volume {}
    }

    BarDivider {
      before: toggleGroup
      after: systemGroup
    }

    BarGroup {
      id: systemGroup

      Network {}

      Bluetooth {}

      Battery {}

      PowerButton {}
    }
  }
}
