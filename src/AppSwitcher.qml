import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// A macOS-style app switcher: one icon per running app (not per window),
// most recently used first, with the chosen app's name underneath. The dock
// drives it (see switcherStep / switcherCommit in Dock.qml). It never takes
// keyboard focus or clicks, so the app keeps focus until the choice is made.
PanelWindow {
  id: switcher

  property var dock: null
  property var showOn: null

  readonly property var keys: dock ? dock.switcherList : []
  readonly property int selected: dock ? dock.switcherIndex : 0
  readonly property bool onFocusedScreen: {
    var monitor = Hyprland.focusedMonitor
    return !!showOn && !!monitor && monitor.name === showOn.name
  }

  visible: !!dock && dock.switcherVisible && onFocusedScreen && keys.length > 0
  color: "transparent"
  WlrLayershell.namespace: "omarchy-app-switcher"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore
  // Only the card takes the mouse; everywhere else clicks go to the apps below.
  mask: Region { item: card }

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  readonly property int iconSize: Math.round(64 * Style.fontScale)
  readonly property int cellPad: Style.spacing.md
  readonly property int cell: iconSize + cellPad * 2

  Rectangle {
    id: card
    anchors.centerIn: parent
    width: row.width + Style.spacing.lg * 2
    height: cell + label.implicitHeight + Style.spacing.lg * 2 + Style.spacing.xs
    radius: Style.cornerRadius * 1.5
    color: Commons.Color.popups.background
    border.width: 1
    border.color: Commons.Color.popups.border
    opacity: switcher.visible ? 1 : 0
    scale: switcher.visible ? 1 : 0.97

    Behavior on opacity { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }

    // Hover picks an app and a click switches to it. A pointer that is merely
    // resting where the card opens does nothing until it actually moves.
    MouseArea {
      id: pointer
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      property real lastX: -1
      property real lastY: -1

      function indexAt(x, y) {
        var i = Math.floor((x - row.x) / switcher.cell)
        var inRow = y >= row.y && y <= row.y + switcher.cell
        return inRow && i >= 0 && i < switcher.keys.length ? i : -1
      }

      onPositionChanged: function(mouse) {
        if (lastX < 0) { lastX = mouse.x; lastY = mouse.y; return }
        if (Math.abs(mouse.x - lastX) + Math.abs(mouse.y - lastY) < 3) return
        lastX = mouse.x; lastY = mouse.y
        var i = indexAt(mouse.x, mouse.y)
        if (i >= 0 && switcher.dock) switcher.dock.switcherSelect(i)
      }
      onClicked: function(mouse) {
        var i = indexAt(mouse.x, mouse.y)
        if (i >= 0 && switcher.dock) { switcher.dock.switcherSelect(i); switcher.dock.switcherCommit() }
      }
    }

    Connections {
      target: switcher
      function onVisibleChanged() { if (!switcher.visible) { pointer.lastX = -1; pointer.lastY = -1 } }
    }

    Row {
      id: row
      x: Style.spacing.lg
      y: Style.spacing.lg
      spacing: 0

      Repeater {
        model: switcher.keys

        delegate: Item {
          id: slot
          required property int index
          required property string modelData
          readonly property var item: switcher.dock ? switcher.dock.itemFor(modelData) : null
          width: switcher.cell
          height: switcher.cell

          Rectangle {
            anchors.fill: parent
            radius: Style.cornerRadius
            color: Commons.Color.popups.text
            opacity: slot.index === switcher.selected ? 0.18 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(100); easing.type: Easing.OutCubic } }
          }

          Image {
            x: switcher.cellPad
            y: switcher.cellPad
            width: switcher.iconSize
            height: switcher.iconSize
            source: slot.item && switcher.dock ? switcher.dock.iconFor(slot.item) : ""
            sourceSize: Qt.size(switcher.iconSize * 2, switcher.iconSize * 2)
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
            asynchronous: true
          }
        }
      }
    }

    Text {
      id: label
      textFormat: Text.PlainText
      readonly property real wanted: row.x + switcher.selected * switcher.cell + (switcher.cell - width) / 2
      x: Math.max(Style.spacing.sm, Math.min(card.width - width - Style.spacing.sm, wanted))
      width: Math.min(implicitWidth, card.width - Style.spacing.sm * 2)
      elide: Text.ElideRight
      anchors.bottom: parent.bottom
      anchors.bottomMargin: Style.spacing.lg
      color: Commons.Color.popups.text
      font.family: Style.font.family
      font.pixelSize: Style.font.body
      text: {
        var item = switcher.dock ? switcher.dock.itemFor(switcher.keys[switcher.selected]) : null
        if (!item) return ""
        var entry = switcher.dock.entryFor(item)
        var agentNames = { "org.omarchy.agent.agy": "Antigravity CLI", "org.omarchy.agent.claude": "Claude Code" }
        var name = entry && entry.name ? entry.name : (agentNames[item.key] || item.key)
        return item.windows.length > 1 ? name + "  (" + item.windows.length + ")" : name
      }
    }
  }
}
