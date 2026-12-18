pragma Singleton
import QtQuick
import Quickshell.Hyprland

// Whether Hyprland's "panels" submap is active: SUPER + AltGr has been
// pressed and the next letter will open a bar panel. The bar answers by
// swapping each panel's icon for its letter and outlining itself.
QtObject {
  id: root

  property bool active: false

  // panelId -> the letter that opens it in the submap. Mirrors the `panels`
  // table in hyprland/config/default/keybindings.lua; change a letter in one
  // and change it in the other.
  readonly property var keys: ({
    power: "P",
    network: "N",
    bluetooth: "B",
    calendar: "C",
    volume: "V",
    media: "M",
    pomodoro: "H",
    brightness: "L",
    translate: "T"
  })

  // Hyprland announces every submap change as `submap>>name`, with an empty
  // name on the way back to the default binds. It sends nothing on startup,
  // so a shell reloaded mid-mode starts outside it -- the next key resets the
  // submap anyway.
  property Connections _events: Connections {
    target: Hyprland

    function onRawEvent(event) {
      if (event.name === "submap")
        root.active = event.data === "panels";
    }
  }
}
