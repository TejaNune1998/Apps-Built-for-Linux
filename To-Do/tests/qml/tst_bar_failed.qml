import QtQuick
import QtTest

// When `to-do.sh --today` prints nothing usable, the widget says so instead of showing old data.
Item {
  width: 100
  height: 40
  Loader { id: loader; source: "../../omarchy/BarWidget.qml" }
  TestCase {
    name: "TodoBarFailed"
    when: windowShown
    function test_failure_is_reported() {
      compare(loader.item.failed, true)
      compare(loader.item.dueCount, 0)
    }
  }
}
