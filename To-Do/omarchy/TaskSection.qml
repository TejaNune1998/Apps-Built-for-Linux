import QtQuick

// A titled card with a list of tasks ("Due" or "Starting").
Column {
  id: sec

  property string title: ""
  property var tasks: []
  property int offset: 0       // index of the first row in the whole list (keyboard selection)
  property int kbIndex: -1
  property string ff: "sans-serif"
  property real u: 1
  property color colText: "#F4F4F4"
  property color colMuted: "#929292"
  property color colSurface: "#202020"
  property color colRaised: "#383838"
  property color colAccent: "#2589D8"
  property color colBorder: Qt.rgba(1, 1, 1, 0.08)

  visible: tasks.length > 0
  spacing: 8 * u

  Row {
    spacing: 8 * sec.u
    Text {
      objectName: "sectionTitle"
      text: sec.title
      color: sec.colText
      font.family: sec.ff
      font.pixelSize: Math.round(15 * sec.u)
      font.bold: true
    }
    Text {
      objectName: "sectionCount"
      anchors.baseline: parent.children[0].baseline
      text: String(sec.tasks.length)
      color: sec.colMuted
      font.family: sec.ff
      font.pixelSize: Math.round(12 * sec.u)
    }
  }

  Rectangle {
    width: sec.width
    height: rows.implicitHeight + 24 * sec.u
    radius: 12 * sec.u
    color: sec.colSurface
    border.width: 1
    border.color: sec.colBorder

    Column {
      id: rows
      x: 16 * sec.u
      y: 12 * sec.u
      width: parent.width - 32 * sec.u
      Repeater {
        model: sec.tasks
        TaskRow {
          width: rows.width
          task: modelData
          selected: sec.kbIndex === sec.offset + index
          ff: sec.ff
          u: sec.u
          colText: sec.colText
          colMuted: sec.colMuted
          colRaised: sec.colRaised
          colAccent: sec.colAccent
        }
      }
    }
  }
}
