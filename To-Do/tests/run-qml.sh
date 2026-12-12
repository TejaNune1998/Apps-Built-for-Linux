#!/usr/bin/env bash
# QML tests of the menu bar plugin (panel, icon). They run against small stand-ins for the
# Omarchy shell components in tests/qml/stubs. Needs Qt 6 qmltestrunner and QML modules:
#   Debian/Ubuntu: qt6-declarative-dev-tools qml6-module-qtquick qml6-module-qtquick-controls
#                  qml6-module-qtquick-shapes qml6-module-qtquick-window qml6-module-qttest
#                  qml6-module-qtquick-templates
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER=""
for c in qmltestrunner6 qmltestrunner /usr/lib/qt6/bin/qmltestrunner /usr/lib/qt6/bin/qmltestrunner6; do
  command -v "$c" >/dev/null 2>&1 && { RUNNER="$c"; break; }
  [[ -x "$c" ]] && { RUNNER="$c"; break; }
done
[[ -n "$RUNNER" ]] || { echo "skip: qmltestrunner (Qt 6) not found"; exit 0; }
cd "$ROOT/tests/qml" || exit 1
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QML_XHR_ALLOW_FILE_READ=1   # the stub Process reads a feed file
status=0
run() {   # run <test file> <feed file content>
  printf '%s' "$2" > /tmp/stubtoday.json
  "$RUNNER" -input "$1" -import "$ROOT/tests/qml/stubs" 2>&1 | grep -E "^(PASS|FAIL|XFAIL|Totals|   Actual|   Expected|Warning)" | grep -v "initTestCase\|cleanupTestCase"
  [[ ${PIPESTATUS[0]} -eq 0 ]] || status=1
}
GOOD='{"date":"2026-11-28","dayLabel":"Sat 28 Nov","updated":"20:18","starting":3,"due":3,"overdue":1,"items":[]}'
run tst_panel.qml "$GOOD"
run tst_bar.qml "$GOOD"
run tst_bar_failed.qml "this is not json"
exit $status
