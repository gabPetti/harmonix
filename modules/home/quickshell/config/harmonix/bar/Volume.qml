import QtQuick
import "../theme"
import "../components"
import "../services"

BarPill {
  id: root

  readonly property int percent: Math.round(Audio.volume * 100)
  readonly property int micPercent: Math.round(Audio.micVolume * 100)

  active: popup.visible
  fill: Audio.muted ? 0 : Audio.volume
  track: true

  onClicked: popup.toggle()
  onRightClicked: Audio.toggleMute()
  onMiddleClicked: Audio.toggleMute()
  onScrolled: direction => Audio.adjustVolume(direction * 0.05)

  StyledText {
    visible: !PanelMode.active
    text: Icons.volume(root.percent, Audio.muted)
    color: Audio.muted ? Colors.outline : Colors.fg
    font.pixelSize: Theme.iconSize
  }

  PanelKey {
    panelId: "volume"
  }

  PercentLabel {
    value: root.percent
    color: Audio.muted ? Colors.outline : Colors.fg
  }

  BarPopup {
    id: popup

    anchorItem: root
    panelId: "volume"
    contentWidth: 360

    SectionLabel {
      text: "Output"
    }

    SliderRow {
      icon: Icons.volume(root.percent, Audio.muted)
      muted: Audio.muted
      value: root.percent
      onActivated: Audio.toggleMute()
      onMoved: target => Audio.setVolume(target / 100)
    }

    SectionLabel {
      visible: Audio.source !== null
      text: "Input"
    }

    SliderRow {
      visible: Audio.source !== null
      icon: Audio.micMuted ? Icons.micMuted : Icons.mic
      muted: Audio.micMuted
      value: root.micPercent
      onActivated: Audio.toggleMicMute()
      onMoved: target => Audio.setMicVolume(target / 100)
    }

    SectionLabel {
      visible: Audio.sinks.length > 1
      text: "Outputs"
    }

    Repeater {
      model: Audio.sinks.length > 1 ? Audio.sinks : []

      delegate: GeneralRow {
        required property var modelData

        active: modelData === Audio.sink
        icon: modelData === Audio.sink ? Icons.check : "󰓃"
        title: modelData.nickname || modelData.description || modelData.name
        onClicked: Audio.setSink(modelData)
      }
    }
  }
}
