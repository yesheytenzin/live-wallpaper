import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Bar icon for Live Wallpaper: opens the picker on click and reflects
// live/static state in its tooltip. The picker itself (image-selector
// overlay) applies any selection, so no Panel is needed here.
BarWidget {
    id: root
    moduleName: "tenzin.live-wallpaper"

    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    readonly property string pluginId: "tenzin.live-wallpaper"
    readonly property string home: Quickshell.env("HOME")
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || home + "/.local/state"
    readonly property string script: home + "/.config/omarchy/plugins/" + pluginId + "/live-wallpaper.sh"
    readonly property string videoState: stateHome + "/omarchy/live-wallpaper/video"
    readonly property string currentBackground: stateHome + "/omarchy/current/background"

    property bool isLive: false
    property string stateName: ""

    function refreshStatus() {
        if (!statusProc.running) statusProc.running = true
    }

    function openPicker() {
        if (!pickerProc.running) pickerProc.running = true
    }

    Process {
        id: statusProc
        // Output is inherently bounded (~135 bytes): single line, name truncated.
        command: ["/usr/bin/bash", "-c", "v=\"$1\"; c=\"$2\"; live=0; name=\"\"; if [[ ! -L \"$v\" && -s \"$v\" ]]; then r=$(head -c 4096 \"$v\" 2>/dev/null | tr -d '\\000\\n'); if [[ -n $r ]]; then live=1; name=$(basename -- \"$r\"); fi; fi; if [[ $live == 0 ]]; then t=$(readlink -f \"$c\" 2>/dev/null || true); [[ -n $t ]] && name=$(basename -- \"$t\"); fi; printf '%s\\t%s' \"$live\" \"${name:0:128}\"", "_", root.videoState, root.currentBackground]
        property string out: ""
        stdout: SplitParser { onRead: function(d){ statusProc.out += d } }
        onRunningChanged: if (running) statusWatchdog.restart(); else statusWatchdog.stop()
        onExited: function(code){
            statusWatchdog.stop()
            var parts = (statusProc.out || "").split("\t")
            root.isLive = parts[0] === "1"
            root.stateName = (parts[1] || "").substring(0, 128)
            statusProc.out = ""
        }
    }

    Timer { id: statusWatchdog; interval: 8000; repeat: false; onTriggered: if (statusProc.running) statusProc.running = false }

    Process {
        id: pickerProc
        // No args = open picker and apply selection (same as desktop double-click).
        command: [root.script]
        onRunningChanged: if (running) pickerWatchdog.restart(); else pickerWatchdog.stop()
        onExited: root.refreshStatus()
    }

    // The script itself caps a picker session at ~5 minutes; this only guards hangs.
    Timer { id: pickerWatchdog; interval: 330000; repeat: false; onTriggered: if (pickerProc.running) pickerProc.running = false }

    Timer {
        id: pollTimer
        interval: 15000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refreshStatus()
    }

    BarIconButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: "󰸉"
        slotSize: Style.bar.statusSlot
        tooltipText: root.stateName !== ""
            ? ("Live Wallpaper • " + (root.isLive ? "▶ " : "") + root.stateName + " • click to change")
            : "Live Wallpaper • click to change"
        onPressed: function(btn){
            if (btn === Qt.LeftButton) root.openPicker()
        }
    }

    Component.onCompleted: refreshStatus()
}
