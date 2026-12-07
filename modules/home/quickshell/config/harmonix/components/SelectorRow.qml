import QtQuick
import QtQuick.Layouts
import "../theme"

// The Selector row: a button at each end and a title between them, like the
// calendar's month header. h presses the left button and l the right; Enter
// raises `activated`, for a selector that has somewhere to go back to (the
// calendar's current month) and is inert on one that doesn't.
NavRow {
  id: root

  property string title: ""
  // A dimmer word after the title, for state the title alone doesn't carry.
  property string detail: ""
  property string leftIcon: Icons.chevronLeft
  property string rightIcon: Icons.chevronRight
  // Whether the glyphs are Material Symbols ligatures -- see UsageRing.symbol.
  property bool symbol: false
  property bool leftEnabled: true
  property bool rightEnabled: true

  signal leftClicked
  signal rightClicked
  signal activated

  function activate(): void {
    root.activated();
  }

  function adjust(direction: int): void {
    if (direction < 0 && root.leftEnabled)
      root.leftClicked();
    else if (direction > 0 && root.rightEnabled)
      root.rightClicked();
  }

  IconButton {
    icon: root.leftIcon
    symbol: root.symbol
    size: Theme.rowButton
    enabled: root.leftEnabled
    opacity: enabled ? 1 : 0.4
    onClicked: root.leftClicked()
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: Theme.contentSpacing

    Item {
      Layout.fillWidth: true
    }

    StyledText {
      text: root.title
      font.weight: Font.DemiBold
    }

    StyledText {
      visible: root.detail !== ""
      text: root.detail
      color: Colors.accent
      font.pixelSize: Theme.fontSizeSmall
    }

    Item {
      Layout.fillWidth: true
    }
  }

  IconButton {
    icon: root.rightIcon
    symbol: root.symbol
    size: Theme.rowButton
    enabled: root.rightEnabled
    opacity: enabled ? 1 : 0.4
    onClicked: root.rightClicked()
  }
}
