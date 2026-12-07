import QtQuick
import QtQuick.Layouts
import "../theme"

// The Toggler row: a title, and a switch on the right that Enter flips -- the
// Wi-Fi and Bluetooth radios, night light. h and l do nothing here.
NavRow {
  id: root

  property string title: ""
  property bool checked: false

  signal toggled

  function activate(): void {
    root.toggled();
  }

  StyledText {
    Layout.fillWidth: true
    text: root.title
    color: Colors.fg
    elide: Text.ElideRight
  }

  ToggleSwitch {
    checked: root.checked
    onToggled: root.toggled()
  }
}
