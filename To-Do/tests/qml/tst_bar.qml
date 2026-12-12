import QtQuick
import QtTest
import Quickshell

// The menu bar icon: reads the feed, shows the badge, opens the panel, launches the app.
Item {
  id: top
  width: 300
  height: 200

  Loader { id: loader; width: 40; height: 28; source: "../../omarchy/BarWidget.qml" }

  function all(item, name, out) {
    if (item.objectName === name) out.push(item)
    for (var i = 0; i < item.children.length; i++) all(item.children[i], name, out)
    return out
  }

  TestCase {
    name: "TodoBar"
    when: windowShown

    function test_feed_is_read_at_start() {
      var w = loader.item
      compare(w.failed, false)
      compare(w.dueCount, 3)
      compare(w.feed.starting, 3)
      compare(w.feed.dayLabel, "Sat 28 Nov")
    }

    function test_tooltip() {
      var tip = all(loader.item, "button", [])[0].tooltipText
      verify(tip.indexOf("Today: 3 due, 3 starting") === 0, tip)
      verify(tip.indexOf("1 overdue") > 0, tip)
      verify(tip.indexOf("Click: show today's tasks") > 0, tip)
    }

    function test_badge_shows_due_count() {
      var holder = Qt.createQmlObject("import QtQuick; Item { width: 24; height: 24 }", top)
      var icon = all(loader.item, "button", [])[0].iconComponent.createObject(holder)
      var badge = all(icon, "badge", [])[0]
      verify(badge.visible)
      compare(badge.children[0].text, "3")
    }

    function test_command_paths() {
      compare(loader.item.cli, "/tmp/stubhome/.To-Do/scripts/to-do.sh")
      compare(loader.item.launcher, "/tmp/stubhome/.To-Do/scripts/to-do-launch.sh")
    }

    function test_click_toggles_the_panel() {
      var w = loader.item
      var panel = w.opened   // the stub panel starts open
      all(w, "button", [])[0].pressed(Qt.LeftButton)
      compare(w.opened, !panel)
      all(w, "button", [])[0].pressed(Qt.RightButton)
      compare(w.opened, !panel, "other buttons do nothing")
    }

    function test_launch_starts_the_app_and_closes_the_panel() {
      var w = loader.item
      w.open()
      verify(w.opened)
      Quickshell.launched = []
      w.launch()
      compare(Quickshell.launched.length, 1)
      compare(Quickshell.launched[0][0], "/tmp/stubhome/.To-Do/scripts/to-do-launch.sh")
      verify(!w.opened, "the panel closes after launching")
    }

    function test_icon_screenshot() {
      var big = Qt.createQmlObject("import QtQuick; Rectangle { width: 240; height: 240; color: '#0d0d0d' }", top)
      var holder = Qt.createQmlObject("import QtQuick; Item { x: 40; y: 40; width: 24; height: 24; transformOrigin: Item.TopLeft; scale: 6 }", big)
      all(loader.item, "button", [])[0].iconComponent.createObject(holder)
      wait(50)
      grabImage(big).save("/tmp/todo_icon.png")
    }
  }
}
