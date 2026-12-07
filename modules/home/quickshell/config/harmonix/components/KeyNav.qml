import QtQuick

// The keyboard over a panel's rows: j and k walk them top to bottom -- the
// only way from one to the next, there is no sideways -- and h, l and Enter
// go to whichever is selected, to mean what that kind of row says they mean
// (components/NavRow.qml lists the six). q and Escape leave.
//
// A row joins the walk by declaring `navigable` and a `selected` flag, and
// answering `activate()` and/or `adjust(direction)`. Nothing here knows what
// any of them are.
Item {
  id: root

  property Item container: null
  property Item current: null

  signal dismissed

  anchors.fill: parent
  focus: true

  // Rebuilt on every keypress rather than cached: these panels list networks,
  // devices and sinks that appear and disappear underneath the selection.
  function items(): var {
    const found = [];

    const walk = item => {
      for (const child of item.children) {
        if (!child.visible)
          continue;
        // A navigable item is a leaf: a row owns its buttons, and stopping on
        // each of them separately would make the walk go sideways.
        if (child.navigable === true)
          found.push(child);
        else
          walk(child);
      }
    };

    if (root.container)
      walk(root.container);

    // By where they sit rather than by declaration order: a Repeater's
    // delegates land after everything declared beside it.
    found.sort((a, b) => a.mapToItem(root.container, 0, 0).y - b.mapToItem(root.container, 0, 0).y);

    return found;
  }

  function select(item: Item): void {
    root.current = item;
    for (const candidate of root.items())
      candidate.selected = candidate === item;
  }

  // Opening a panel puts the cursor on its first item, so j/k and Enter have
  // somewhere to start without a keypress to get there.
  function first(): void {
    const found = root.items();
    root.select(found.length > 0 ? found[0] : null);
  }

  // h and l belong to the selected row alone; on one that has no use for
  // them (a GeneralRow, a TogglerRow) they do nothing.
  function adjust(direction: int): void {
    root.current?.adjust?.(direction);
  }

  function move(delta: int): void {
    const found = root.items();
    if (found.length === 0)
      return;

    const at = found.indexOf(root.current);
    // Nothing selected yet: j starts at the top, k at the end.
    root.select(at === -1 ? found[delta > 0 ? 0 : found.length - 1]
      : found[Math.max(0, Math.min(found.length - 1, at + delta))]);
  }

  Keys.onPressed: event => {
    switch (event.key) {
    case Qt.Key_Escape:
    case Qt.Key_Q:
      root.dismissed();
      break;
    case Qt.Key_J:
    case Qt.Key_Down:
      root.move(1);
      break;
    case Qt.Key_K:
    case Qt.Key_Up:
      root.move(-1);
      break;
    case Qt.Key_L:
    case Qt.Key_Right:
      root.adjust(1);
      break;
    case Qt.Key_H:
    case Qt.Key_Left:
      root.adjust(-1);
      break;
    case Qt.Key_Return:
    case Qt.Key_Enter:
    case Qt.Key_Space:
      root.current?.activate?.();
      break;
    default:
      // Anything the panel has no use for stays unaccepted.
      return;
    }
    event.accepted = true;
  }
}
