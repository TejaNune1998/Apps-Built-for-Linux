import QtQuick
// Stand-in for the shell's panel container: a dark rounded surface with 16px padding.
Rectangle {
  property var anchorItem; property var owner; property var bar; property bool open
  property var focusTarget; property real contentWidth: 300; property real contentHeight: 300
  function fittedContentWidth(w) { return w }
  function fittedContentHeight(h) { return h }
  default property alias body: holder.data
  width: contentWidth + 32; height: contentHeight + 32
  color: "#090909"; radius: 14; border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.1)
  Item { id: holder; x: 16; y: 16; width: contentWidth; height: contentHeight }
  Component.onCompleted: if (focusTarget) focusTarget.forceActiveFocus()
}
