import QtQuick
import "../theme"
import "../components"
import "../services"

BarPill {
  id: root

  active: popup.visible

  onClicked: popup.toggle()

  StyledText {
    visible: !PanelMode.active
    text: Icons.power
    color: root.active || root.hovered ? Colors.critical : Colors.fgDim
    font.pixelSize: Theme.iconSize
  }

  PanelKey {
    panelId: "power"
  }

  BarPopup {
    id: popup

    anchorItem: root
    panelId: "power"
    contentWidth: 228

    GeneralRow {
      icon: Icons.lockScreen
      title: "Lock"
      onClicked: {
        popup.close();
        Power.lock();
      }
    }

    GeneralRow {
      icon: Icons.suspend
      title: "Suspend"
      onClicked: {
        popup.close();
        Power.suspend();
      }
    }

    GeneralRow {
      icon: Icons.logout
      title: "Log out"
      onClicked: {
        popup.close();
        Power.logout();
      }
    }

    GeneralRow {
      icon: Icons.reboot
      title: "Reboot"
      iconColor: Colors.warning
      onClicked: {
        popup.close();
        Power.reboot();
      }
    }

    GeneralRow {
      icon: Icons.power
      title: "Shut down"
      iconColor: Colors.critical
      onClicked: {
        popup.close();
        Power.shutdown();
      }
    }
  }
}
