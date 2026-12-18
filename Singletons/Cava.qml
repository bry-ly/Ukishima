pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property int bars: 5
    property var levels: []
    property bool active: false

    property bool available: false
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool enabled: Flags.musicViz && available
    property bool awake: false
    property double lastAudioMs: 0
    readonly property bool wanted: enabled && awake

    PwObjectTracker {
        objects: [root.sink].filter(Boolean)
    }

    PwNodePeakMonitor {
        id: sinkPeak
        node: root.sink
        enabled: root.enabled && root.sink !== null
        onPeakChanged: {
            if (!root.enabled)
                return;
            if (sinkPeak.peak > 0.002) {
                const now = Date.now();
                if (now - root.lastAudioMs > 500)
                    root.lastAudioMs = now;
                if (!root.awake)
                    root.awake = true;
            }
        }
    }

    Connections {
        target: Players
        function onPlayingChanged() {
            if (Players.playing)
                root.wake();
        }
    }

    function wake() {
        root.lastAudioMs = Date.now();
        if (!root.awake)
            root.awake = true;
    }

    readonly property string config: "[general]\n"
        + "bars = " + bars + "\nframerate = 30\nautosens = 0\nsensitivity = 5500\n"
        + "[input]\nmethod = pipewire\nsource = auto\n"
        + "[output]\nmethod = raw\nraw_target = /dev/stdout\ndata_format = ascii\n"
        + "ascii_max_range = 1000\nbar_delimiter = 59\nframe_delimiter = 10\n"
        + "channels = mono\nmono_option = average\n"
        + "[smoothing]\nnoise_reduction = 0.77\n"

    onEnabledChanged: {
        if (!enabled) {
            awake = false;
            lastAudioMs = 0;
            levels = [];
            active = false;
        } else if (Players.playing) {
            root.wake();
        }
    }

    onWantedChanged: {
        if (!wanted) {
            cavaProc.running = false;
            relaunch.stop();
            idle.stop();
            levels = [];
            active = false;
        } else if (!cavaProc.running) {
            cavaProc.running = true;
        }
    }

    Component.onCompleted: {
        cavaProc.running = wanted;
        if (Players.playing)
            root.wake();
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.awake
        onTriggered: {
            if (sinkPeak.peak > 0.002)
                root.lastAudioMs = Date.now();
            if (Date.now() - root.lastAudioMs > 8000)
                root.awake = false;
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v cava >/dev/null 2>&1"]
        onExited: (code) => root.available = (code === 0)
    }

    Process {
        id: cavaProc
        command: ["sh", "-c", "printf '%s' \"$1\" | cava -p /dev/stdin", "_", root.config]
        stdout: SplitParser {
            onRead: (line) => {
                if (!line)
                    return;
                const parts = line.split(";");
                const out = [];
                let peak = 0;
                for (let i = 0; i < root.bars; i++) {
                    const v = (parseInt(parts[i]) || 0) / 1000;
                    out.push(v);
                    if (v > peak)
                        peak = v;
                }
                let moved = false;
                for (let i = 0; i < root.bars; i++) {
                    if (Math.abs(out[i] - (root.levels[i] || 0)) > 0.015) {
                        moved = true;
                        break;
                    }
                }
                if (moved)
                    root.levels = out;
                if (peak > 0.02) {
                    root.active = true;
                    idle.restart();
                }
            }
        }
        onExited: if (root.wanted) relaunch.restart()
    }

    Timer {
        id: relaunch
        interval: 1500
        onTriggered: if (root.wanted) cavaProc.running = true
    }

    Timer {
        id: idle
        interval: 450
        onTriggered: root.active = false
    }
}
