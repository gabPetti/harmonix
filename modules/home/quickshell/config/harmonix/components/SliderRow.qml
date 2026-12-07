import QtQuick
import QtQuick.Layouts
import "../theme"

// The Slider row: a button, a slider and a readout. h and l move the value
// through its interval [from, to] by `step`; Enter presses the button -- mute,
// where there is something to mute. Where there isn't (`button: false`) the
// glyph is only a label and Enter does nothing.
//
// The interval is the row's, not the slider's: a percentage is 0..100, a seek
// bar is 0..the track's length in seconds. ValueSlider only ever sees 0..1.
NavRow {
  id: root

  property string icon: ""
  // Set when `icon` is a Material Symbols ligature -- see UsageRing.symbol.
  property bool symbol: false
  property bool button: true
  property real from: 0
  property real to: 100
  property real step: 5
  property real value: 0
  property string label: `${Math.round(root.value)}%`
  // Dims the fill and lights the button, for a muted channel.
  property bool muted: false

  readonly property real span: Math.max(1e-9, root.to - root.from)

  signal moved(real target)
  signal activated

  function clamp(target: real): real {
    return Math.max(root.from, Math.min(root.to, target));
  }

  function adjust(direction: int): void {
    root.moved(root.clamp(root.value + direction * root.step));
  }

  function activate(): void {
    if (root.button)
      root.activated();
  }

  IconButton {
    visible: root.icon !== "" && root.button
    icon: root.icon
    symbol: root.symbol
    active: root.muted
    accentColor: Colors.critical
    size: Theme.rowButton
    onClicked: root.activated()
  }

  StyledText {
    visible: root.icon !== "" && !root.button
    text: root.icon
    color: root.selected ? Colors.accent : Colors.fgDim
    font.family: root.symbol ? Theme.symbolFont : Theme.font
    font.pixelSize: Theme.iconSize
    font.variableAxes: root.symbol ? ({ "FILL": 1, "opsz": Theme.iconSize }) : ({})
  }

  ValueSlider {
    emphasized: root.selected
    value: (root.value - root.from) / root.span
    step: root.step / root.span
    fillColor: root.muted ? Colors.outline : Colors.accent
    onMoved: target => root.moved(root.clamp(root.from + target * root.span))
  }

  StyledText {
    Layout.minimumWidth: Theme.rowReadout
    horizontalAlignment: Text.AlignRight
    text: root.label
    color: Colors.fgDim
  }
}
