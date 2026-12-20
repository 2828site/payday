import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

BarWidget {
  id: root

  moduleName: "eric.payday"

  // A property rather than a constant so `omarchy agent look plugin` can point
  // the preview at a sample config without changing the real setting.
  property string configPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/payday/config.json"
  readonly property string configHome: configPath.substring(0, configPath.lastIndexOf("/"))

  property int paydayDay: 1
  property date today: root.startOfToday()

  readonly property var schedule: Model.schedule(root.paydayDay, root.today)
  readonly property int daysLeft: schedule.daysLeft
  readonly property bool isPayday: schedule.isPayday
  readonly property date upcomingPayday: schedule.upcoming
  readonly property var formatLocale: Qt.locale(I18n.formatLocale)
  readonly property string upcomingText: upcomingPayday.toLocaleDateString(formatLocale, formatLocale.dateFormat(Locale.LongFormat))

  readonly property string barLabel: isPayday
    ? strings.t("bar.today")
    : strings.tn("bar.days", daysLeft).arg(I18n.formatNumber(daysLeft))

  readonly property string tooltip: isPayday
    ? strings.t("bar.todayTooltip").arg(upcomingText)
    : strings.t("bar.nextPayday").arg(upcomingText)

  function startOfToday() {
    const now = new Date()
    return new Date(now.getFullYear(), now.getMonth(), now.getDate())
  }

  // One timer for the next local midnight, not a polling loop: the label
  // changes only when the date does.
  function armMidnight() {
    const now = new Date()
    const next = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 0, 0, 1)
    midnightTimer.interval = Math.max(1000, Math.min(next.getTime() - now.getTime(), 2147483647))
    midnightTimer.restart()
  }

  function applyConfig(raw) {
    root.paydayDay = Model.parsePayday(raw)
    root.today = root.startOfToday()
    root.armMidnight()
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  FileView {
    id: configFile
    path: root.configPath
    watchChanges: true
    atomicWrites: true
    blockLoading: true
    printErrors: false
    onLoaded: root.applyConfig(text())
    onLoadFailed: root.applyConfig("")
    onFileChanged: reload()
  }

  // A first save creates the file, and later saves replace it by atomic
  // rename. Watching the directory catches both when the file watcher can't.
  FileView {
    path: root.configHome
    watchChanges: true
    printErrors: false
    onFileChanged: configFile.reload()
  }

  Timer {
    id: midnightTimer
    repeat: false
    onTriggered: {
      root.today = root.startOfToday()
      root.armMidnight()
    }
  }

  Component.onCompleted: {
    root.today = root.startOfToday()
    root.armMidnight()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F00F0}"
    labelText: root.vertical ? "" : root.barLabel
    active: root.isPayday
    tooltipText: root.tooltip
    onPressed: function(mouseButton) {
      if (!root.bar) return
      root.bar.run("omarchy-launch-or-focus payday \"uwsm-app -- payday\"")
    }
  }
}
