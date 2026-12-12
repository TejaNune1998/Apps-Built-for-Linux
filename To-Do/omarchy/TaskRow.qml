import QtQuick
import QtQuick.Shapes

// One line of the Today list: icon, time, title, label.
Item {
  id: row

  property var task: ({})
  property bool selected: false
  property string ff: "sans-serif"
  property real u: 1
  property color colText: "#F4F4F4"
  property color colMuted: "#929292"
  property color colRaised: "#383838"
  property color colAccent: "#2589D8"

  readonly property bool over: task.overdue === true
  readonly property bool isStart: task.kind === "start"
  readonly property string titleText: (task.sub === true ? "↳ " : "") + (task.title || "")
  readonly property color iconColor: over ? colText : colMuted

  height: Math.round(36 * u)

  // keyboard selection: raised surface with an accent marker
  Rectangle {
    visible: row.selected
    x: -4 * row.u
    width: row.width + 8 * row.u
    height: row.height
    radius: 8 * row.u
    color: row.colRaised
  }
  Rectangle {
    visible: row.selected
    x: -4 * row.u
    y: 8 * row.u
    width: 3 * row.u
    height: row.height - 16 * row.u
    radius: 1.5 * row.u
    color: row.colAccent
  }

  Shape {
    x: 2 * row.u
    anchors.verticalCenter: parent.verticalCenter
    width: 16
    height: 16
    antialiasing: true
    ShapePath {   // start: a small play triangle
      fillColor: "transparent"
      strokeColor: row.isStart ? row.iconColor : "transparent"
      strokeWidth: 1.5
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: "M5.2 3.4 L5.2 12.6 L12.6 8 Z" }
    }
    ShapePath {   // due: a small clock
      fillColor: "transparent"
      strokeColor: row.isStart ? "transparent" : row.iconColor
      strokeWidth: 1.5
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: "M8 1.8 A6.2 6.2 0 1 0 8 14.2 A6.2 6.2 0 1 0 8 1.8 Z M8 4.8 L8 8 L10.2 9.4" }
    }
  }

  Text {
    id: timeText
    objectName: "time"
    x: 28 * row.u
    anchors.verticalCenter: parent.verticalCenter
    text: row.task.time || ""
    color: row.over ? row.colText : row.colMuted
    font.family: row.ff
    font.pixelSize: Math.round(13 * row.u)
  }

  Text {
    id: labelText
    objectName: "label"
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    text: row.task.label || ""
    color: row.colMuted
    font.family: row.ff
    font.pixelSize: Math.round(11 * row.u)
  }

  Row {
    x: 72 * row.u
    anchors.verticalCenter: parent.verticalCenter
    spacing: 8 * row.u

    Text {
      id: titleLabel
      objectName: "title"
      text: row.titleText
      color: row.colText
      font.family: row.ff
      font.pixelSize: Math.round(14 * row.u)
      elide: Text.ElideRight
      width: Math.min(implicitWidth, row.width - 72 * row.u - labelText.implicitWidth - 12 * row.u
        - (tag.visible ? tag.width + 8 * row.u : 0))
    }
    Rectangle {
      id: tag
      objectName: "overdueTag"
      visible: row.over
      anchors.verticalCenter: parent.verticalCenter
      width: tagText.implicitWidth + 12 * row.u
      height: 18 * row.u
      radius: 5 * row.u
      color: row.selected ? "#202020" : row.colRaised
      Text {
        id: tagText
        anchors.centerIn: parent
        text: "Overdue"
        color: row.colText
        font.family: row.ff
        font.pixelSize: Math.round(11 * row.u)
      }
    }
  }
}
