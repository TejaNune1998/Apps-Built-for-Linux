import QtQuick
QtObject {
  id: p
  property var command: []
  property bool running: false
  property var stdout: null
  signal exited(int code)
  onRunningChanged: {
    if (!running) return
    var code = 0
    if (stdout && command[1] === "--today") {
      var x = new XMLHttpRequest(); x.open("GET", "file:///tmp/stubtoday.json", false); x.send()
      if (x.responseText === "") code = 1
      else { stdout.text = x.responseText; stdout.streamFinished() }
    }
    running = false
    exited(code)
  }
}
