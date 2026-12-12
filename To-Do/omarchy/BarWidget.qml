import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui

// Menu bar icon of To-Do. Click it to see the tasks that start or are due today.
BarWidget {
  id: root
  moduleName: "todo"

  readonly property string cli: Quickshell.env("HOME") + "/.To-Do/scripts/to-do.sh"
  readonly property string launcher: Quickshell.env("HOME") + "/.To-Do/scripts/to-do-launch.sh"

  // what `to-do.sh --today` prints
  property var feed: ({ date: "", dayLabel: "", updated: "", starting: 0, due: 0, overdue: 0, items: [] })
  property bool failed: false
  property bool again: false
  readonly property int dueCount: Number(feed.due || 0)

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function refresh() { if (reader.running) again = true; else reader.running = true }
  function launch() { Quickshell.execDetached([root.launcher]); close() }

  function open() { refresh(); if (panelLoader.item) panelLoader.item.open() }
  function close() { if (panelLoader.item) panelLoader.item.close() }
  function toggle() { if (!opened) refresh(); if (panelLoader.item) panelLoader.item.toggle() }
  function closeForPopoutSwitch() { if (panelLoader.item) panelLoader.item.closeForPopoutSwitch() }

  function injectPanel() {
    if (!panelLoader.item) return
    panelLoader.item.bar = root.bar
    panelLoader.item.anchorItem = button
    panelLoader.item.hostWidget = root
  }

  Process {
    id: reader
    command: [root.cli, "--today"]
    stdout: StdioCollector {
      onStreamFinished: {
        try { root.feed = JSON.parse(text); root.failed = false } catch (e) { root.failed = true }
      }
    }
    onExited: function(exitCode) {
      if (exitCode !== 0) root.failed = true
      if (root.again) { root.again = false; reader.running = true }
    }
  }

  // the list changes with the clock (overdue, a new day), so look again every minute
  Timer {
    interval: 60000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  implicitWidth: Math.max(34, button.implicitWidth)
  implicitHeight: button.implicitHeight
  onBarChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    onLoaded: { root.injectPanel(); Qt.callLater(root.injectPanel) }
  }

  // BarIconButton is the shell's own icon button: it handles size, hover, tooltip and clicks
  BarIconButton {
    id: button
    objectName: "button"
    anchors.fill: parent
    implicitWidth: 34
    bar: root.bar
    labelText: ""
    tooltipText: root.failed ? "To-Do: could not read today's tasks"
      : "Today: " + root.dueCount + " due, " + Number(root.feed.starting || 0) + " starting"
        + (Number(root.feed.overdue || 0) > 0 ? "\n" + root.feed.overdue + " overdue" : "")
        + "\nClick: show today's tasks"

    // The To-Do logo: rounded outline, green tick, empty box and two lines. The outline
    // follows the shell foreground colour, the tick stays green, the badge is the accent.
    iconComponent: Component {
      Item {
        id: logo
        width: 24
        height: 24
        readonly property color ink: Qt.alpha(Commons.Color.foreground, 0.92)

        Shape {
          anchors.fill: parent
          antialiasing: true

          ShapePath {   // outer rounded square
            fillColor: "transparent"
            strokeColor: logo.ink
            strokeWidth: 1.3
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M5.84 2.4 H18.14 A2.4 2.4 0 0 1 20.54 4.8 V19.2 A2.4 2.4 0 0 1 18.14 21.6 H5.84 A2.4 2.4 0 0 1 3.44 19.2 V4.8 A2.4 2.4 0 0 1 5.84 2.4 Z" }
          }
          ShapePath {   // green tick
            fillColor: "transparent"
            strokeColor: "#48D880"
            strokeWidth: 1.45
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M7.92 8.64 L9.52 10.24 L12.16 7.08" }
          }
          ShapePath {   // empty checkbox
            fillColor: "transparent"
            strokeColor: logo.ink
            strokeWidth: 1.3
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M8.48 13.12 H10.88 A0.64 0.64 0 0 1 11.52 13.76 V16.16 A0.64 0.64 0 0 1 10.88 16.8 H8.48 A0.64 0.64 0 0 1 7.84 16.16 V13.76 A0.64 0.64 0 0 1 8.48 13.12 Z" }
          }
          ShapePath {   // the two lines
            fillColor: "transparent"
            strokeColor: logo.ink
            strokeWidth: 1.3
            capStyle: ShapePath.RoundCap
            PathSvg { path: "M14.32 8.88 H17.28 M14.32 14.88 H17.28" }
          }
        }

        // how many tasks are due today
        Rectangle {
          objectName: "badge"
          visible: root.dueCount > 0
          x: logo.width - width + 4
          y: -4
          width: Math.max(12, badgeText.implicitWidth + 6)
          height: 12
          radius: 6
          color: "#2589D8"
          Text {
            id: badgeText
            anchors.centerIn: parent
            text: root.dueCount > 9 ? "9+" : String(root.dueCount)
            color: "#FFFFFF"
            font.pixelSize: 8
            font.bold: true
          }
        }
      }
    }

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) root.toggle()
    }
  }
}
