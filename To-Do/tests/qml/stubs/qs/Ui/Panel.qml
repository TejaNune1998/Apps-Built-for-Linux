import QtQuick
Item {
  property string moduleName
  property bool manageIpc
  property var bar: null
  property bool opened: true
  property int lastSwitch: 0
  property bool popoutSwitchClosing: false
  property color barForeground: "#e6e6e6"
  property var controller: QtObject { function show() {} function hide() {} }
  function open() { opened = true }
  function close() { opened = false }
  function toggle() { opened = !opened }
  function switchPanel(d) { lastSwitch = d }
  function closeForPopoutSwitch() {}
}
