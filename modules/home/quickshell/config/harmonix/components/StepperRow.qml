import QtQuick
import QtQuick.Layouts
import "../theme"

// The Stepper row: a whole number between a minus and a plus. h and l step
// it, the buttons do the same for the pointer, and Enter puts it back to
// `defaultValue` -- the way out after wandering from 25 to 90.
NavRow {
  id: root

  property string icon: ""
  // Set when `icon` is a Material Symbols ligature rather than a Nerd Font
  // codepoint -- see UsageRing.symbol.
  property bool symbol: false
  property string title: ""
  property string unit: ""
  property int value: 0
  property int defaultValue: 0
  property int minimum: 0
  property int maximum: 999
  property int step: 1

  signal moved(int target)

  function commit(target: int): void {
    const clamped = Math.max(root.minimum, Math.min(root.maximum, target));
    if (clamped !== root.value)
      root.moved(clamped);
  }

  function adjust(direction: int): void {
    root.commit(root.value + direction * root.step);
  }

  function activate(): void {
    root.commit(root.defaultValue);
  }

  StyledText {
    visible: root.icon !== ""
    text: root.icon
    color: root.selected ? Colors.accent : Colors.fgDim
    font.family: root.symbol ? Theme.symbolFont : Theme.font
    font.pixelSize: Theme.iconSize
    font.variableAxes: root.symbol ? ({ "FILL": 1, "opsz": Theme.iconSize }) : ({})
  }

  StyledText {
    Layout.fillWidth: true
    text: root.title
    color: Colors.fg
    elide: Text.ElideRight
  }

  IconButton {
    icon: Icons.minus
    symbol: true
    size: Theme.stepperButton
    enabled: root.value > root.minimum
    opacity: enabled ? 1 : 0.4
    onClicked: root.adjust(-1)
  }

  // Its own chip so it reads as the value being changed rather than as a
  // label between two buttons; wide enough for three digits, so the buttons
  // either side of it hold still as it grows.
  Rectangle {
    implicitWidth: Theme.stepperField
    implicitHeight: Theme.stepperButton
    radius: 8
    color: root.value === root.defaultValue ? Qt.alpha(Colors.bg1, 0.5) : Colors.accentSoft

    Behavior on color {
      ColorAnimation { duration: Theme.animFast }
    }

    RowLayout {
      anchors.centerIn: parent
      spacing: 3

      StyledText {
        text: String(root.value)
        color: Colors.fg
      }

      StyledText {
        visible: root.unit !== ""
        text: root.unit
        color: Colors.fgDim
        font.pixelSize: Theme.fontSizeSmall
      }
    }
  }

  IconButton {
    icon: Icons.plus
    symbol: true
    size: Theme.stepperButton
    enabled: root.value < root.maximum
    opacity: enabled ? 1 : 0.4
    onClicked: root.adjust(1)
  }
}
