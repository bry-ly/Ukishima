pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/format.js" as Fmt

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string defaultDir: home + "/Videos/Recordings"
    readonly property string thumbDir: (Quickshell.env("XDG_CACHE_HOME") || (home + "/.cache")) + "/ukishima/rec-thumbs/"
    readonly property string thumbScript: Config.hyprPath("scripts", "rec-thumbs.sh")
    readonly property string outDir: {
        var d = Flags.recordDir;
        return d && d.length > 0 ? d : defaultDir;
    }

    onOutDirChanged: refreshRecent()

    property int fps: Flags.recordFps
    onFpsChanged: Flags.recordFps = fps
    property string quality: Flags.recordQuality
    onQualityChanged: Flags.recordQuality = quality
    property bool captureCursor: Flags.recordCursor
    onCaptureCursorChanged: Flags.recordCursor = captureCursor
    property bool micOn: Flags.recordMic
    onMicOnChanged: Flags.recordMic = micOn
    property bool desktopOn: Flags.recordDesktop
    onDesktopOnChanged: Flags.recordDesktop = desktopOn

    property bool recording: false
    /** Wall-clock anchor for the active recording, so stalls never drift the clock. */
    property real elapsedAnchorMs: 0
    /** Seconds since the active recording began; shared by every indicator. */
    property int elapsed: 0
    readonly property string elapsedLabel: Fmt.fmtRecDuration(elapsed)
    /**
     * True when the recorder exited with an error; suppresses the "stopped"
     * OSD. Cleared whenever a new process starts or an existing one is adopted.
     */
    property bool lastExitFailed: false
    /** True when the current recording was already running and picked up on reload. */
    property bool adopted: false
    /** Timestamps of the last start and stop/exit; guard stale in-flight polls. */
    property real lastStartMs: 0
    property real lastStopMs: 0
    /** Single shared pulse (1 = full, 0.35 = dim), owned by the animation
     *  below; every recording indicator binds to it read-only. */
    property real pulse: 1
    property bool recorderOpen: false
    property string currentFile: ""
    property var recent: []
    readonly property int recentCount: recent.length

    property int countdown: 0
    readonly property bool counting: countdown > 0
    property string pendingTarget: ""

    property bool quickChoosing: false
    property bool quickScreenChoosing: false
    property string quickMon: ""

    signal targetReady(string token)
    signal targetAborted()

    function beginCountdown(token) {
        pendingTarget = token;
        var n = Flags.recordCountdown;
        if (n > 0) {
            countdown = n;
            cdTimer.restart();
        } else {
            countdown = 0;
            cdTimer.stop();
            start(token);
            pendingTarget = "";
        }
    }

    function cancel() {
        cdTimer.stop();
        countdown = 0;
        pendingTarget = "";
    }

    Timer {
        id: cdTimer
        interval: 1000
        repeat: true
        running: false
        onTriggered: {
            root.countdown -= 1;
            if (root.countdown <= 0) {
                cdTimer.stop();
                root.start(root.pendingTarget);
                root.pendingTarget = "";
            }
        }
    }

    Connections {
        target: root
        function onTargetReady(token) {
            root.beginCountdown(token);
        }
        function onTargetAborted() {
            root.cancel();
        }
    }

    function syncElapsed() {
        if (elapsedAnchorMs <= 0)
            return;
        elapsed = Math.max(0, Math.floor((Date.now() - elapsedAnchorMs) / 1000));
    }

    onRecordingChanged: {
        if (recording) {
            cancel();
            quickChoosing = false;
            quickScreenChoosing = false;
        } else {
            syncElapsed();
            adopted = false;
        }
    }

    SequentialAnimation {
        running: root.recording && !Flags.reduceMotion
        loops: Animation.Infinite
        NumberAnimation {
            target: root
            property: "pulse"
            from: 1.0
            to: 0.35
            duration: 550
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            target: root
            property: "pulse"
            from: 0.35
            to: 1.0
            duration: 550
            easing.type: Easing.InOutSine
        }
    }

    Timer {
        id: elapsedTimer
        interval: 1000
        repeat: true
        running: root.recording
        onTriggered: root.syncElapsed()
    }

    readonly property var monitors: {
        var out = [];
        var sc = Quickshell.screens;
        for (var i = 0; i < sc.length; i++) {
            var s = sc[i];
            out.push({ name: s.name, w: s.width, h: s.height, label: s.name + " · " + s.width + "×" + s.height });
        }
        return out;
    }

    readonly property var qualityPreset: ({
        medium: "medium",
        high: "high",
        ultra: "very_high",
        lossless: "ultra"
    })

    function timestamp() {
        return Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss");
    }

    function audioArg() {
        var sources = [];
        if (desktopOn)
            sources.push("default_output");
        if (micOn)
            sources.push("default_input");
        return sources.join("|");
    }

    readonly property bool picking: windowProc.running
    readonly property bool busy: recording || recProc.running || picking

    function prepareScreen(name) {
        if (busy)
            return;
        targetReady(name && name.length > 0 ? name : "screen");
    }

    function prepareWindow() {
        if (busy)
            return;
        windowProc.running = true;
    }

    function buildArgs(captureToken, file) {
        var args = ["gpu-screen-recorder", "-w", captureToken,
                    "-f", String(fps), "-q", qualityPreset[quality] || "high",
                    "-cursor", captureCursor ? "yes" : "no"];
        var a = audioArg();
        if (a.length > 0)
            args = args.concat(["-a", a]);
        args = args.concat(["-o", file]);
        return args;
    }

    function start(captureToken) {
        if (recording || recProc.running)
            return;
        var file = outDir + "/recording_" + timestamp() + ".mp4";
        mkdirProc.command = ["mkdir", "-p", outDir];
        mkdirProc.pendingToken = captureToken;
        mkdirProc.pendingFile = file;
        mkdirProc.running = true;
    }

    function stop() {
        if (!recording)
            return;
        lastStopMs = Date.now();
        stopProc.command = ["pkill", "-SIGINT", "-f", "(^|/)gpu-screen-recorder"];
        stopProc.running = true;
    }

    function refreshRecent() {
        if (thumbProc.running)
            return;
        thumbProc.running = true;
    }

    function clearRecent() {
        var newest = 0;
        for (var i = 0; i < recent.length; i++)
            newest = Math.max(newest, recent[i].mtime);
        Flags.recordClearedBefore = newest;
        recent = [];
    }

    function openFile(path) {
        openProc.command = ["xdg-open", path];
        openProc.running = true;
    }

    function openDir() {
        openProc.command = ["xdg-open", outDir];
        openProc.running = true;
    }

    function pickDir() {
        pickProc.command = ["sh", "-c",
            "d=\"$1\"; if command -v kdialog >/dev/null 2>&1; then kdialog --getexistingdirectory \"$d\"; else zenity --file-selection --directory --filename=\"$d/\"; fi",
            "_", outDir];
        pickProc.running = true;
    }

    Process {
        id: openProc
    }

    Process {
        id: pickProc
        stdout: StdioCollector {
            onStreamFinished: {
                var dir = this.text.trim();
                if (dir.length > 0)
                    Flags.recordDir = dir;
            }
        }
    }

    Process {
        id: windowProc
        command: ["sh", "-c",
            "if [ -n \"${HYPRLAND_INSTANCE_SIGNATURE:-}\" ] && command -v hyprctl >/dev/null 2>&1; then "
            + "hyprctl clients -j | jq -r '.[] | \"\\(.at[0]),\\(.at[1]) \\(.size[0])x\\(.size[1])\"' | slurp -f \"%wx%h+%x+%y\"; "
            + "else slurp -f \"%wx%h+%x+%y\"; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                var geom = this.text.trim();
                if (geom.length > 0)
                    root.targetReady(geom);
                else
                    root.targetAborted();
            }
        }
        onExited: function(exitCode) {
            if (exitCode !== 0)
                root.targetAborted();
        }
    }

    Process {
        id: mkdirProc
        property string pendingToken: ""
        property string pendingFile: ""
        onExited: {
            root.currentFile = pendingFile;
            recProc.command = root.buildArgs(pendingToken, pendingFile);
            recProc.running = true;
        }
    }

    Process {
        id: recProc
        stderr: StdioCollector { id: recErr }
        onStarted: {
            root.lastExitFailed = false;
            root.adopted = false;
            root.elapsedAnchorMs = Date.now();
            root.elapsed = 0;
            root.lastStartMs = root.elapsedAnchorMs;
            root.recording = true;
        }
        onExited: function(exitCode) {
            root.lastStopMs = Date.now();
            if (exitCode !== 0)
                root.lastExitFailed = true;
            root.recording = false;
            if (exitCode !== 0) {
                var msg = recErr.text.trim();
                failProc.command = ["notify-send", "-a", "Ukishima", "-u", "critical",
                    "Recording failed", msg.length > 0 ? msg : "gpu-screen-recorder exited " + exitCode];
                failProc.running = true;
            } else {
                savedProc.running = true;
                Qt.callLater(root.refreshRecent);
            }
        }
    }

    Process {
        id: failProc
    }

    Process {
        id: stopProc
    }

    Process {
        id: savedProc
        command: ["notify-send", "-a", "Ukishima", "Recording saved",
            root.currentFile.substring(root.currentFile.lastIndexOf("/") + 1)]
    }

    Process {
        id: thumbProc
        command: ["sh", root.thumbScript, root.outDir]
        onExited: listProc.running = true
    }

    Process {
        id: listProc
        command: ["sh", "-c",
            "d=\"$1\"; [ -d \"$d\" ] || exit 0; find \"$d\" -maxdepth 1 -type f -name 'recording_*.mp4' -printf '%T@\\t%s\\t%p\\n' | sort -rn | head -n 40",
            "_", root.outDir]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.split("\n");
                var out = [];
                for (var i = 0; i < lines.length; i++) {
                    var cols = lines[i].split("\t");
                    if (cols.length < 3)
                        continue;
                    var mtime = parseFloat(cols[0]);
                    if (mtime <= Flags.recordClearedBefore)
                        continue;
                    var path = cols[2];
                    var name = path.substring(path.lastIndexOf("/") + 1);
                    out.push({
                        path: path,
                        name: name,
                        mtime: mtime,
                        sizeLabel: root.humanSize(parseFloat(cols[1])),
                        thumb: root.thumbDir + name.replace(/\.mp4$/, "") + ".jpg"
                    });
                }
                root.recent = out;
            }
        }
    }

    function humanSize(bytes) {
        if (bytes >= 1073741824)
            return (bytes / 1073741824).toFixed(1) + " GB";
        if (bytes >= 1048576)
            return Math.round(bytes / 1048576) + " MB";
        if (bytes >= 1024)
            return Math.round(bytes / 1024) + " KB";
        return bytes + " B";
    }

    Process {
        id: pollProc
        command: ["sh", "-c",
            "p=$(pgrep -f '(^|/)gpu-screen-recorder' | head -n 1); "
            + "if [ -n \"$p\" ]; then ps -o etimes= -p \"$p\" 2>/dev/null | tr -d ' '; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                var txt = this.text.trim();
                var running = txt.length > 0;
                var now = Date.now();
                if (running && !root.recording) {
                    // Our own start is still in flight or a poll launched just
                    // before stop() landed after the exit handler; ignore the
                    // stale sample rather than adopt/revive it.
                    if (root.mkdirProc.running || root.recProc.running)
                        return;
                    if (now - root.lastStopMs <= 1500)
                        return;
                    // Adopted an already-running recorder (e.g. after a shell
                    // reload): anchor the shared timer to the process age.
                    var secs = parseInt(txt, 10);
                    if (isNaN(secs) || secs < 0)
                        secs = 0;
                    root.lastExitFailed = false;
                    root.adopted = true;
                    root.elapsedAnchorMs = now - secs * 1000;
                    root.elapsed = secs;
                }
                if (!running && root.recording) {
                    // Ignore a "not running" sample from just before our new
                    // process appeared; the Process signal owns that edge.
                    if (root.recProc.running
                        || (root.lastStartMs > 0 && now - root.lastStartMs <= 1500))
                        return;
                }
                if (running !== root.recording) {
                    root.recording = running;
                    if (!running)
                        Qt.callLater(root.refreshRecent);
                }
            }
        }
    }

    // Polls while recording or while the Recorder surface is open; external
    // starts made with neither active are picked up when either becomes true.
    Timer {
        interval: 1000
        running: root.recording || root.recorderOpen
        repeat: true
        onTriggered: if (!pollProc.running) pollProc.running = true
    }

    Component.onCompleted: {
        refreshRecent();
        pollProc.running = true;
    }
}
