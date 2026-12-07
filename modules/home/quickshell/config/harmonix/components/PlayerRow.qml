import QtQuick
import QtQuick.Layouts
import "../theme"

// The Player row: three buttons, centred, the middle one larger. Enter
// presses the middle one, h the left and l the right -- a transport, read the
// way it is laid out.
NavRow {
  id: root

  // Whether the glyphs are Material Symbols ligatures rather than Nerd Font
  // codepoints. All three or none: a transport in two fonts doesn't line up.
  property bool symbol: false

  property string leftIcon: ""
  property string middleIcon: ""
  property string rightIcon: ""
  property string leftTooltip: ""
  property string middleTooltip: ""
  property string rightTooltip: ""
  property bool leftEnabled: true
  property bool middleEnabled: true
  property bool rightEnabled: true
  // Lights the middle button: playing, running.
  property bool middleActive: false

  signal leftClicked
  signal middleClicked
  signal rightClicked

  function activate(): void {
    if (root.middleEnabled)
      root.middleClicked();
  }

  function adjust(direction: int): void {
    if (direction < 0 && root.leftEnabled)
      root.leftClicked();
    else if (direction > 0 && root.rightEnabled)
      root.rightClicked();
  }

  Item {
    Layout.fillWidth: true
  }

  IconButton {
    icon: root.leftIcon
    symbol: root.symbol
    size: Theme.playerSideButton
    enabled: root.leftEnabled
    opacity: enabled ? 1 : 0.4
    tooltipText: root.leftTooltip
    onClicked: root.leftClicked()
  }

  IconButton {
    icon: root.middleIcon
    symbol: root.symbol
    size: Theme.playerButton
    iconSize: Theme.iconSizeLarge
    active: root.middleActive
    enabled: root.middleEnabled
    opacity: enabled ? 1 : 0.4
    tooltipText: root.middleTooltip
    onClicked: root.middleClicked()
  }

  IconButton {
    icon: root.rightIcon
    symbol: root.symbol
    size: Theme.playerSideButton
    enabled: root.rightEnabled
    opacity: enabled ? 1 : 0.4
    tooltipText: root.rightTooltip
    onClicked: root.rightClicked()
  }

  Item {
    Layout.fillWidth: true
  }
}
