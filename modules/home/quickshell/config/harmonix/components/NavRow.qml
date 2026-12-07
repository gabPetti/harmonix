import QtQuick
import QtQuick.Layouts
import "../theme"

// What every keyboard stop in a panel is built on. A panel's walk
// (components/KeyNav.qml) is one vertical list of these and nothing else, so
// j and k are the only way between them; what h, l and Enter do is up to the
// row, and there are six kinds of answer:
//
//   SliderRow    h/l move a value through its interval, Enter its button
//   TogglerRow   Enter flips the switch
//   PlayerRow    h/Enter/l press the left/middle/right button
//   StepperRow   h/l step a value, Enter puts it back to its default
//   SelectorRow  h/l press the buttons at either end, Enter the title
//   GeneralRow   Enter only
//
// The selection outline lives here rather than in each of them, so the cursor
// reads the same whichever kind it is on. Declared children land in a row
// inset from the outline.
Rectangle {
  id: root

  default property alias content: row.data
  property alias spacing: row.spacing

  readonly property bool navigable: true
  property bool selected: false

  // Whether the whole row is one click target. Only a row with no buttons of
  // its own turns it on (GeneralRow): over the others it would swallow the
  // clicks meant for them.
  property bool clickable: false
  readonly property bool hovered: area.containsMouse

  // Named apart from the clicked signals the rows themselves declare: a
  // PlayerRow's rightClicked is its right-hand button, not a right click.
  signal rowClicked(bool secondary)

  Layout.fillWidth: true
  implicitHeight: Math.max(Theme.rowHeight, row.implicitHeight + Theme.rowInset * 2)
  radius: Theme.rowRadius
  color: root.selected ? Colors.hoverSoft : "transparent"
  border.width: root.selected ? Theme.rowOutline : 0
  border.color: Colors.accent

  Behavior on color {
    ColorAnimation { duration: Theme.animFast }
  }

  RowLayout {
    id: row

    anchors.fill: parent
    anchors.leftMargin: Theme.rowPadding
    anchors.rightMargin: Theme.rowPadding
    spacing: Theme.popupGap
  }

  MouseArea {
    id: area

    anchors.fill: parent
    enabled: root.clickable
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: event => root.rowClicked(event.button === Qt.RightButton)
  }
}
