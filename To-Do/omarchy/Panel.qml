import QtQuick
import QtQuick.Shapes
import qs.Commons
import qs.Ui

// The panel under the menu bar icon: what starts or is due today, like the
// Today panel of the To-Do TUI. Look and sizes follow ui-design-system.md.
Panel {
  id: root
  moduleName: "todo"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  property int kbIndex: -1          // keyboard selection over all rows, -1 = none

  readonly property var feed: hostWidget && hostWidget.feed ? hostWidget.feed : ({ items: [] })
  readonly property var items: feed.items || []
  readonly property var dueItems: items.filter(function(i) { return i.kind === "due" })
  readonly property var startItems: items.filter(function(i) { return i.kind === "start" })
  readonly property int rowCount: dueItems.length + startItems.length
  readonly property bool failed: hostWidget ? hostWidget.failed === true : false
  readonly property string ff: root.bar ? root.bar.fontFamily : Style.font.family
  readonly property real u: Style.space(1)

  // design system palette: dark surfaces, accent only for selection and the main action
  readonly property color cSurface: "#202020"
  readonly property color cRaised: "#383838"
  readonly property color cAccent: "#2589D8"
  readonly property color cText: "#F4F4F4"
  readonly property color cMuted: "#929292"
  readonly property color cBorder: Qt.rgba(1, 1, 1, 0.08)

  function launch() { if (hostWidget) hostWidget.launch() }

  function summary() {
    if (failed) return "Could not read the tasks"
    if (rowCount === 0) return "Nothing scheduled"
    var s = Number(feed.starting || 0) + " starting · " + Number(feed.due || 0) + " due"
    if (Number(feed.overdue || 0) > 0) s += " · " + feed.overdue + " overdue"
    return s
  }

  function handleKey(event) {
    if (event.key === Qt.Key_Down || event.key === Qt.Key_J) {
      if (rowCount > 0) kbIndex = Math.min(rowCount - 1, kbIndex + 1)
      event.accepted = true
    } else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) {
      if (rowCount > 0) kbIndex = Math.max(0, kbIndex - 1)
      event.accepted = true
    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
      root.launch()
      event.accepted = true
    } else if (event.key === Qt.Key_Escape && kbIndex >= 0) {
      kbIndex = -1            // the first Esc clears the selection, the next one closes
      event.accepted = true
    }
  }

  onOpenedChanged: { if (opened) kbIndex = -1 }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.hostWidget || root
    bar: root.bar
    open: root.opened
    focusTarget: keys
    contentWidth: panel.fittedContentWidth(Style.space(400))
    contentHeight: panel.fittedContentHeight(col.implicitHeight)

    PanelKeyCatcher {
      id: keys
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      Keys.priority: Keys.BeforeItem
      Keys.onPressed: function(event) { root.handleKey(event) }

      Column {
        id: col
        objectName: "content"
        width: parent.width
        spacing: Style.space(16)

        // header: title and date
        Item {
          width: parent.width
          height: heading.implicitHeight
          Text {
            id: heading
            objectName: "heading"
            text: "Today"
            color: root.cText
            font.family: root.ff
            font.pixelSize: Math.round(21 * root.u)
            font.bold: true
          }
          Text {
            objectName: "date"
            anchors.right: parent.right
            anchors.baseline: heading.baseline
            text: root.feed.dayLabel || ""
            color: root.cMuted
            font.family: root.ff
            font.pixelSize: Math.round(12 * root.u)
          }
        }

        Text {
          objectName: "summary"
          topPadding: -Style.space(8)
          text: root.summary()
          color: root.cMuted
          font.family: root.ff
          font.pixelSize: Math.round(12 * root.u)
        }

        // nothing today
        Rectangle {
          objectName: "emptyCard"
          visible: !root.failed && root.rowCount === 0
          width: parent.width
          height: Math.round(52 * root.u)
          radius: Math.round(12 * root.u)
          color: root.cSurface
          border.width: 1
          border.color: root.cBorder
          Text {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.round(16 * root.u)
            text: "Nothing starts or is due today"
            color: root.cMuted
            font.family: root.ff
            font.pixelSize: Math.round(13 * root.u)
          }
        }

        // the list could not be read
        Rectangle {
          objectName: "errorCard"
          visible: root.failed
          width: parent.width
          height: Math.round(52 * root.u)
          radius: Math.round(12 * root.u)
          color: root.cSurface
          border.width: 1
          border.color: root.cBorder
          Text {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.round(16 * root.u)
            width: parent.width - Math.round(32 * root.u)
            elide: Text.ElideRight
            text: "Is To-Do installed? Run the setup again."
            color: root.cMuted
            font.family: root.ff
            font.pixelSize: Math.round(13 * root.u)
          }
        }

        TaskSection {
          objectName: "dueSection"
          width: parent.width
          title: "Due"
          tasks: root.dueItems
          offset: 0
          kbIndex: root.kbIndex
          ff: root.ff
          u: root.u
          colText: root.cText
          colMuted: root.cMuted
          colSurface: root.cSurface
          colRaised: root.cRaised
          colAccent: root.cAccent
          colBorder: root.cBorder
        }

        TaskSection {
          objectName: "startSection"
          width: parent.width
          title: "Starting"
          tasks: root.startItems
          offset: root.dueItems.length
          kbIndex: root.kbIndex
          ff: root.ff
          u: root.u
          colText: root.cText
          colMuted: root.cMuted
          colSurface: root.cSurface
          colRaised: root.cRaised
          colAccent: root.cAccent
          colBorder: root.cBorder
        }

        // footer: when it was read, and the one main action
        Item {
          width: parent.width
          height: Math.round(36 * root.u)

          Text {
            objectName: "updated"
            anchors.verticalCenter: parent.verticalCenter
            text: root.feed.updated ? "Updated " + root.feed.updated : ""
            color: root.cMuted
            font.family: root.ff
            font.pixelSize: Math.round(11 * root.u)
          }

          Rectangle {
            id: openButton
            objectName: "openButton"
            anchors.right: parent.right
            width: Math.round(130 * root.u)
            height: parent.height
            radius: Math.round(9 * root.u)
            color: openArea.pressed ? Qt.darker(root.cAccent, 1.25)
              : openArea.containsMouse ? Qt.lighter(root.cAccent, 1.12) : root.cAccent
            Behavior on color { ColorAnimation { duration: 90 } }
            Text {
              anchors.centerIn: parent
              text: "Open To-Do"
              color: "#FFFFFF"
              font.family: root.ff
              font.pixelSize: Math.round(13 * root.u)
              font.bold: true
            }
            MouseArea {
              id: openArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.launch()
            }
          }
        }
      }
    }
  }
}
