pragma Singleton
import QtQuick
QtObject {
  property var launched: []
  function env(name) { return name === "HOME" ? "/tmp/stubhome" : null }
  function execDetached(cmd) { launched = launched.concat([cmd]) }
}
