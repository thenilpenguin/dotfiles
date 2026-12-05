import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "thenilpenguin.cloud-sync"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property bool autoPoll: true
  property string timerState: "unknown"
  property string serviceState: "unknown"
  property string serviceResult: "unknown"
  property string lastRunText: "—"
  property real nextElapseMs: 0
  property int secondsLeft: -1

  readonly property string driveGlyph: "\u{F02B6}"
  readonly property bool isSyncing: serviceState === "activating"
  readonly property bool hasError: (serviceResult !== "success" && serviceResult !== "unknown" && serviceResult !== "") || timerState === "failed"
  readonly property bool isOff: timerState !== "active" && timerState !== "unknown"
  readonly property bool showCountdown: timerState === "active" && !isSyncing && secondsLeft >= 0

  function close() { popupOpen = false }

  function sanitizeToken(s) {
    return String(s || "").replace(/[^a-zA-Z0-9_.: -]/g, "")
  }

  function stateGlyph() {
    if (isSyncing) return "\u{F04E6}"
    if (hasError) return "\u{F0028}"
    if (isOff) return "\u{F04E8}"
    return "\u{F012C}"
  }

  function updateCountdown() {
    if (nextElapseMs <= 0) {
      secondsLeft = -1
      return
    }
    var diff = Math.round((nextElapseMs - Date.now()) / 1000)
    secondsLeft = diff > 0 ? diff : 0
    if (diff <= 0 && !statusProc.running) {
      statusProc.running = true
    }
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: statusProc
    command: [
      "sh", "-c",
      "systemctl --user show rclone-bisync.timer rclone-bisync.service --property=ActiveState,Result,ExecMainExitTimestamp; echo '---TIMER---'; systemctl --user list-timers rclone-bisync.timer --no-legend --no-pager -l"
    ]
    stdout: StdioCollector {
      onStreamFinished: {
        var parts = text.split("---TIMER---")
        var showOut = parts[0] || ""
        var timerOut = parts[1] || ""
        var blocks = showOut.trim().split("\n\n")
        if (blocks.length >= 1) {
          var tLines = blocks[0].split("\n")
          for (var i = 0; i < tLines.length; i++) {
            var eq = tLines[i].indexOf("=")
            if (eq < 0) continue
            var k = tLines[i].slice(0, eq)
            var v = tLines[i].slice(eq + 1).trim()
            if (k === "ActiveState") root.timerState = root.sanitizeToken(v)
          }
        }
        if (blocks.length >= 2) {
          var sLines = blocks[1].split("\n")
          for (var j = 0; j < sLines.length; j++) {
            var seq = sLines[j].indexOf("=")
            if (seq < 0) continue
            var sk = sLines[j].slice(0, seq)
            var sv = sLines[j].slice(seq + 1).trim()
            if (sk === "ActiveState") root.serviceState = root.sanitizeToken(sv)
            if (sk === "Result") root.serviceResult = root.sanitizeToken(sv)
            if (sk === "ExecMainExitTimestamp" && sv !== "") root.lastRunText = root.sanitizeToken(sv)
          }
        }
        var m = timerOut.match(/(\d{4})-(\d{2})-(\d{2})\s+(\d{2}):(\d{2}):(\d{2})/)
        if (m) {
          root.nextElapseMs = new Date(
            parseInt(m[1], 10), parseInt(m[2], 10) - 1, parseInt(m[3], 10),
            parseInt(m[4], 10), parseInt(m[5], 10), parseInt(m[6], 10)
          ).getTime()
        } else {
          root.nextElapseMs = 0
        }
        root.updateCountdown()
      }
    }
  }

  Timer {
    id: pollTimer
    interval: 5000
    running: root.autoPoll
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!statusProc.running) statusProc.running = true
    }
  }

  Timer {
    id: tickTimer
    interval: 1000
    running: root.popupOpen && root.timerState === "active" && root.nextElapseMs > 0
    repeat: true
    onTriggered: root.updateCountdown()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    fixedWidth: contentRow.implicitWidth + scaledHorizontalMargin * 2
    active: root.hasError
    dimmed: root.isOff && !root.hasError
    tooltipText: strings.t("title") + " — " + root.timerState + " (" + root.serviceResult + ")\n" + strings.t("tooltip")

    readonly property color paintColor: active && useActiveColor ? activeColor : foreground

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        root.serviceState = "activating"
        root.bar.run("systemctl --user start rclone-bisync.service")
      } else {
        root.popupOpen = !root.popupOpen
      }
    }

    Row {
      id: contentRow
      anchors.centerIn: parent
      spacing: Style.space(4)
      scale: button.pressScale

      OpticalGlyph {
        width: Style.bar.iconSize + 2
        height: button.height
        text: root.driveGlyph
        fontFamily: button.fontFamily
        fontSize: button.fontSize
        paintedSize: Style.bar.iconSize
        color: button.paintColor
      }

      OpticalGlyph {
        id: statusIcon
        visible: root.isSyncing || root.hasError || root.isOff
        width: visible ? Style.bar.iconSize : 0
        height: button.height
        text: root.stateGlyph()
        fontFamily: button.fontFamily
        fontSize: button.fontSize
        paintedSize: Math.max(9, Style.bar.iconSize - 2)
        color: button.paintColor
        rotation: 0

        NumberAnimation on rotation {
          running: root.isSyncing && !Style.reduceMotion
          from: 0
          to: -360
          duration: 1000
          loops: Animation.Infinite
          onRunningChanged: if (!running) statusIcon.rotation = 0
        }
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(300))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(6)

      Text {
        textFormat: Text.PlainText
        text: root.driveGlyph + "  " + strings.t("title")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }
      Text {
        textFormat: Text.PlainText
        text: root.stateGlyph() + "  " + strings.t("timer") + ": " + root.timerState + (root.secondsLeft >= 0 ? " (" + root.secondsLeft + "s)" : "")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
      Text {
        textFormat: Text.PlainText
        text: strings.t("service") + ": " + root.serviceState + " (" + root.serviceResult + ")"
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
      Text {
        textFormat: Text.PlainText
        text: strings.t("lastRun") + ": " + root.lastRunText
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        wrapMode: Text.WordWrap
        width: parent.width
      }
    }
  }
}
