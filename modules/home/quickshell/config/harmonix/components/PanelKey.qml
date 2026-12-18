import QtQuick
import "../theme"
import "../services"

// The letter that opens a panel from Hyprland's panel mode, shown in place of
// the pill's icon while that mode is on. Placed beside the icon rather than
// swapped into its text, because several icons are drawn in the symbol font,
// which has no plain letters; the icon hides itself with `!PanelMode.active`.
StyledText {
  required property string panelId

  visible: PanelMode.active
  text: PanelMode.keys[panelId] ?? ""
  color: Colors.accent
  font.pixelSize: Theme.iconSize
  font.bold: true
  horizontalAlignment: Text.AlignHCenter
}
