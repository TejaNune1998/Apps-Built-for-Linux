import QtQuick
import QtTest

// Panel of the To-Do menu bar widget: what is shown, keyboard and mouse.
Item {
  id: top
  width: 640
  height: 700

  Rectangle { anchors.fill: parent; color: "#14161a" }   // something behind the panel

  QtObject {
    id: host
    property var feed: ({ items: [] })
    property bool failed: false
    property int launches: 0
    function launch() { launches++ }
    function refresh() {}
  }

  Loader {
    id: loader
    x: 100
    y: 20
    source: "../../omarchy/Panel.qml"
    onLoaded: { item.hostWidget = host; item.anchorItem = top }
  }

  readonly property var sample: ({
    date: "2026-11-28", dayLabel: "Sat 28 Nov", updated: "20:18", starting: 3, due: 3, overdue: 1,
    items: [
      { time: "08:00", kind: "due", title: "Renew SSL certificate", label: "Work", sub: false, parent: "", overdue: true },
      { time: "09:00", kind: "start", title: "TESS-DOCS-Nutanix-Metro-Availability", label: "Personal", sub: false, parent: "", overdue: false },
      { time: "09:00", kind: "start", title: "Prepare Design Document", label: "Personal", sub: true, parent: "Backup", overdue: false },
      { time: "14:00", kind: "start", title: "Review backup logs", label: "Work", sub: false, parent: "", overdue: false },
      { time: "15:00", kind: "due", title: "Prepare Design Document", label: "Personal", sub: true, parent: "Backup", overdue: false },
      { time: "17:30", kind: "due", title: "Send weekly report", label: "Work", sub: false, parent: "", overdue: false }
    ]
  })

  function all(item, name, out) {
    if (item.objectName === name) out.push(item)
    for (var i = 0; i < item.children.length; i++) all(item.children[i], name, out)
    return out
  }
  function one(name) { var r = all(loader.item, name, []); return r.length ? r[0] : null }
  function texts(name) { return all(loader.item, name, []).map(function(t) { return t.text }) }
  function press(key) { loader.item.handleKey({ key: key, accepted: false }) }

  TestCase {
    name: "TodoPanel"
    when: windowShown

    function init() {
      host.failed = false
      host.launches = 0
      host.feed = top.sample
      loader.item.kbIndex = -1
    }

    function test_header_summary_and_date() {
      compare(one("heading").text, "Today")
      compare(one("date").text, "Sat 28 Nov")
      compare(one("summary").text, "3 starting · 3 due · 1 overdue")
      compare(one("updated").text, "Updated 20:18")
    }

    function test_sections_split_and_ordered() {
      var due = one("dueSection"), start = one("startSection")
      verify(due.visible)
      verify(start.visible)
      compare(due.tasks.length, 3)
      compare(start.tasks.length, 3)
      compare(texts("time").join(" "), "08:00 15:00 17:30 09:00 09:00 14:00")
      compare(texts("sectionTitle").join(","), "Due,Starting")
      compare(texts("sectionCount").join(","), "3,3")
    }

    function test_subtask_marker_and_overdue_tag() {
      var titles = texts("title")
      compare(titles[0], "Renew SSL certificate")
      compare(titles[1], "↳ Prepare Design Document")   // a due sub-task
      var tags = all(loader.item, "overdueTag", [])
      compare(tags.length, 6)
      var shown = tags.filter(function(t) { return t.visible })
      compare(shown.length, 1, "only the overdue row has the tag")
    }

    function test_long_title_is_cut_not_overlapping() {
      var rows = all(loader.item, "title", [])
      var longTitle = rows[3]   // first "Starting" row: the long TESS-DOCS title
      verify(longTitle.text.indexOf("TESS-DOCS") === 0)
      verify(longTitle.truncated, "long title must be elided")
      var label = all(loader.item, "label", [])[3]
      verify(longTitle.x + longTitle.width <= label.x + 1, "title must stop before the label")
    }

    function test_empty_day() {
      host.feed = { date: "2026-11-28", dayLabel: "Sat 28 Nov", updated: "20:18", starting: 0, due: 0, overdue: 0, items: [] }
      verify(one("emptyCard").visible)
      verify(!one("dueSection").visible)
      verify(!one("startSection").visible)
      verify(!one("errorCard").visible)
      compare(one("summary").text, "Nothing scheduled")
    }

    function test_unreadable_feed() {
      host.failed = true
      verify(one("errorCard").visible)
      verify(!one("emptyCard").visible)
      compare(one("summary").text, "Could not read the tasks")
    }

    function test_only_due_or_only_start() {
      host.feed = { dayLabel: "Sat 28 Nov", updated: "20:18", starting: 0, due: 1, overdue: 0,
        items: [{ time: "10:00", kind: "due", title: "Pay rent", label: "Personal", sub: false, overdue: false }] }
      verify(one("dueSection").visible)
      verify(!one("startSection").visible)
      compare(one("summary").text, "0 starting · 1 due")
    }

    function test_keyboard_selection() {
      var p = loader.item
      press(Qt.Key_Down); compare(p.kbIndex, 0)
      press(Qt.Key_Down); compare(p.kbIndex, 1)
      for (var i = 0; i < 10; i++) press(Qt.Key_Down)
      compare(p.kbIndex, 5, "stops at the last row")
      press(Qt.Key_Up); compare(p.kbIndex, 4)
      var rows = all(p, "time", [])
      verify(rows.length === 6)
      var sel = []
      var sections = [one("dueSection"), one("startSection")]
      for (var s = 0; s < 2; s++) for (var r = 0; r < sections[s].tasks.length; r++) sel.push(sections[s].offset + r === p.kbIndex)
      compare(sel.filter(function(x) { return x }).length, 1)
      var ev = { key: Qt.Key_Escape, accepted: false }
      p.handleKey(ev)
      compare(p.kbIndex, -1, "first Esc clears the selection")
      verify(ev.accepted)
      var ev2 = { key: Qt.Key_Escape, accepted: false }
      p.handleKey(ev2)
      verify(!ev2.accepted, "second Esc is left to the shell (close)")
    }

    function test_real_key_events_reach_the_panel() {
      loader.item.kbIndex = -1
      loader.item.forceActiveFocus()
      var keys = one("content").parent
      keys.forceActiveFocus()
      keyClick(Qt.Key_Down)
      compare(loader.item.kbIndex, 0)
      keyClick(Qt.Key_Return)
      compare(host.launches, 1, "Enter opens To-Do")
    }

    function test_open_button_launches() {
      var b = one("openButton")
      mouseClick(b, b.width / 2, b.height / 2)
      compare(host.launches, 1)
    }

    function test_selected_row_is_marked() {
      loader.item.kbIndex = 1
      var rows = []
      var secs = [one("dueSection"), one("startSection")]
      for (var s = 0; s < 2; s++) rows = rows.concat(all(secs[s], "time", []).map(function(t) { return t.parent }))
      var marked = rows.filter(function(r) { return r.selected })
      compare(marked.length, 1)
      compare(marked[0].task.time, "15:00")
    }

    function test_screenshot() {
      var img = grabImage(top)
      img.save("/tmp/todo_panel.png")
    }

    function test_screenshot_empty() {
      host.feed = { dayLabel: "Sat 28 Nov", updated: "20:18", starting: 0, due: 0, overdue: 0, items: [] }
      wait(50)
      grabImage(top).save("/tmp/todo_panel_empty.png")
    }
  }
}
