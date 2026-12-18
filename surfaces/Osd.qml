import QtQuick
import Quickshell.Services.Pipewire
import "../Singletons"
import "../components"

Item {
    id: root

    property real s: 1
    property string screenName: ""
    property bool suppressed: false
    /** Hard blocks (critical toast, game mode, quick overlays) that the
     *  recording state change must never override. */
    property bool hardSuppressed: false
    /** The hidden Pill instance only feeds game-mode volume feedback. */
    property bool recordFeedback: true
    property bool expanded: false
    property bool flashing: false
    property string kind: "volume"
    property bool workspaceFlash: true
    property bool armed: false

    readonly property real brightness: Backlight.brightness
    property bool recordStarted: false

    //* Generic message payload (kind "message"): an icon name, a line of text
    //* and an optional 0..1 progress bar along the bottom. -1 hides the bar.
    property string messageIcon: ""
    property string messageText: ""
    property real messageProgress: -1

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property real volume: sink && sink.audio ? Math.max(0, Math.min(1, sink.audio.volume)) : 0

    readonly property var source: Pipewire.defaultAudioSource
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false
    readonly property real micVolume: source && source.audio ? Math.max(0, Math.min(1, source.audio.volume)) : 0

    readonly property real desiredW: kind === "workspace" ? Math.max(120 * s, wsIndicator.implicitWidth + 40 * s)
        : (kind === "track" ? 344 * s
        : (kind === "record" ? (root.recordTimer ? 256 * s : 200 * s) : 248 * s))
    readonly property real desiredH: kind === "track" ? 64 * s : 44 * s

    /**
     * Active workspace name on this monitor. Any switch (Super+arrow,
     * Super+wheel, clicking a dot) changes it, so flashing the workspace OSD
     * here briefly morphs the pill open to show where you landed. The arm timer
     * swallows the initial populate, so login doesn't flash. Skipped while the
     * pill is expanded: the hover/surface pill already shows the live dots with
     * the active one marked, so the OSD would only be a redundant morph.
     *
     * The Status resting face also draws the workspace bars, so "auto" (the
     * default) suppresses the workspace capsule there too. Flags.workspaceOsd
     * switches Auto / Always / Off.
     */
    readonly property bool statusFaceShowsWorkspaces: Flags.mainDisplay === "status"
    readonly property bool workspaceOsdOn: Flags.workspaceOsd === "always"
        || (Flags.workspaceOsd !== "off" && !root.expanded && !root.statusFaceShowsWorkspaces)
    readonly property string activeWsName: Wm.activeWorkspaceName(screenName)
    onActiveWsNameChanged: if (workspaceFlash && activeWsName.length > 0 && root.workspaceOsdOn) flash("workspace");

    readonly property bool onFocusedMonitor: Wm.screenFocused(screenName)

    readonly property bool levelMuted: kind === "volume" ? muted : (kind === "mic" ? micMuted : false)
    readonly property real level: {
        if (kind === "mic") return micVolume;
        if (kind === "brightness") return brightness;
        if (kind === "battery") return Battery.frac;
        return volume;
    }
    readonly property color levelColor: levelMuted ? Theme.vermDim
        : (kind === "brightness" || kind === "battery") ? Theme.flameGlow : Theme.vermLit
    readonly property bool chargeSweepOn: root.visible && root.flashing && root.kind === "battery"
        && Battery.charging && !Flags.reduceMotion
    readonly property bool recordTimer: Flags.recordStatus !== "dot"
    readonly property string glyph: kind === "mic" ? (micMuted ? "mic-off" : "mic")
        : kind === "brightness" ? "sun"
        : kind === "battery" ? "bolt"
        : (muted ? "speaker-off" : "speaker")
    readonly property string pctText: kind === "mic" ? (micMuted ? "off" : Math.round(micVolume * 100) + "%")
        : kind === "brightness" ? Math.round(brightness * 100) + "%"
        : kind === "battery" ? Battery.pct + "%"
        : (muted ? "off" : Math.round(volume * 100) + "%")

    Accessible.role: Accessible.StaticText
    Accessible.name: root.kind === "record"
        ? (root.recordStarted ? "Recording" : "Recording stopped")
            + (root.recordTimer ? ", elapsed " + ScreenRec.elapsedLabel : "")
        : root.kind === "message" ? root.messageText
        : root.kind === "workspace" ? "Workspace " + root.activeWsName
        : root.kind === "volume" ? "Volume " + root.pctText
        : root.kind === "mic" ? "Microphone " + root.pctText
        : root.kind === "brightness" ? "Brightness " + root.pctText
        : root.kind === "battery" ? "Battery " + root.pctText
        : ""

    function flash(which, force) {
        if (!armed)
            return false;
        if (force ? hardSuppressed : suppressed)
            return false;
        if (which !== "workspace" && !onFocusedMonitor)
            return false;
        kind = which;
        flashing = true;
        hideTimer.interval = which === "record" ? 2300 : (which === "battery" ? 2000 : 1800);
        hideTimer.restart();
        return true;
    }

    /**
     * Flash an arbitrary message. Used by the `osd` IPC, so scripts and
     * keybinds can borrow the OSD instead of opening a surface. Deliberately
     * ignores `suppressed`: an explicit message is meant to be seen even over
     * an open surface.
     */
    function flashMessage(icon, text, progress) {
        if (!armed)
            return false;
        root.messageIcon = icon || "";
        root.messageText = text || "";
        root.messageProgress = (progress === undefined || progress === null || isNaN(progress))
            ? -1 : Math.max(0, Math.min(1, progress));
        kind = "message";
        flashing = true;
        hideTimer.interval = 2200;
        hideTimer.restart();
        return true;
    }

    onSuppressedChanged: {
        if (suppressed) {
            hideTimer.stop();
            flashing = false;
        }
    }

    onHardSuppressedChanged: {
        if (hardSuppressed) {
            hideTimer.stop();
            flashing = false;
        }
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: root.armed = true
    }

    Timer {
        id: hideTimer
        interval: 1800
        onTriggered: root.flashing = false
    }

    PwObjectTracker {
        objects: [root.sink, root.source].filter(Boolean)
    }

    Connections {
        target: root.sink && root.sink.audio ? root.sink.audio : null
        function onVolumesChanged() { root.flash("volume"); }
        function onMutedChanged() { root.flash("volume"); }
    }

    Connections {
        target: root.source && root.source.audio ? root.source.audio : null
        function onMutedChanged() { root.flash("mic"); }
    }

    Connections {
        target: Battery
        enabled: Battery.present
        function onChargingChanged() {
            if (Battery.charging)
                root.flash("battery");
        }
    }

    Connections {
        target: ScreenRec
        function onRecordingChanged() {
            root.recordStarted = ScreenRec.recording;
            if (!root.recordFeedback)
                return;
            if (ScreenRec.recording && ScreenRec.adopted)
                return;
            if (!ScreenRec.recording && ScreenRec.lastExitFailed) {
                // The recorder exited with an error (the notification covers
                // it); don't leave a stale "Recording" OSD or flash stopped.
                if (root.kind === "record") {
                    hideTimer.stop();
                    root.flashing = false;
                }
                return;
            }
            // Recording is usually started/stopped from the open Recorder
            // surface, so force may override surface suppression. Harder
            // blocks (critical toast, game mode, quick overlays) still win.
            root.flash("record", true);
        }
    }

    Component.onCompleted: root.recordStarted = ScreenRec.recording

    Connections {
        target: Backlight
        function onChanged() {
            root.flash("brightness");
        }
    }

    Item {
        id: hudFace
        anchors.fill: parent
        visible: root.kind !== "workspace" && root.kind !== "message"

        GlyphIcon {
            id: hudGlyph
            anchors.left: parent.left
            anchors.leftMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: 18 * root.s
            height: 18 * root.s
            name: root.glyph
            color: root.levelMuted ? Theme.dim : Theme.cream
            stroke: 1.7
            visible: root.kind !== "record"
        }

        Text {
            id: hudPct
            visible: root.kind !== "record"
            anchors.right: parent.right
            anchors.rightMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: root.pctText
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 10.5 * root.s
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }

        Rectangle {
            id: hudTrack
            visible: root.kind !== "record"
            anchors.left: hudGlyph.right
            anchors.leftMargin: 10 * root.s
            anchors.right: hudPct.left
            anchors.rightMargin: 10 * root.s
            anchors.verticalCenter: parent.verticalCenter
            height: 5 * root.s
            radius: height / 2
            color: Theme.threadBg

            Rectangle {
                id: hudFill
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * Math.max(0, Math.min(1, root.level))
                radius: parent.radius
                color: root.levelColor
                clip: true
                Behavior on width { NumberAnimation { duration: Motion.fast } }
                Behavior on color { ColorAnimation { duration: Motion.fast } }

                //* Charging sweep, restored from the original battery OSD.
                Rectangle {
                    id: chargeSweep
                    visible: root.chargeSweepOn
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 34 * root.s
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#00ffffff" }
                        GradientStop { position: 0.5; color: "#55ffe6d6" }
                        GradientStop { position: 1.0; color: "#00ffffff" }
                    }
                    NumberAnimation on x {
                        from: -chargeSweep.width
                        to: hudFill.width
                        duration: 1200
                        loops: Animation.Infinite
                        running: root.chargeSweepOn
                    }
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 15 * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: 10 * root.s
            height: width
            radius: width / 2
            color: root.recordStarted ? Theme.verm : Theme.dim
            visible: root.kind === "record"
            opacity: (!root.recordStarted || Flags.reduceMotion) ? 1 : ScreenRec.pulse
        }

        Text {
            visible: root.kind === "record"
            Accessible.ignored: true
            anchors.left: parent.left
            anchors.leftMargin: 34 * root.s
            anchors.right: root.recordTimer ? recordElapsed.left : parent.right
            anchors.rightMargin: root.recordTimer ? 10 * root.s : 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: root.recordStarted ? "Recording" : "Recording stopped"
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 12 * root.s
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Text {
            id: recordElapsed
            visible: root.kind === "record" && root.recordTimer
            Accessible.ignored: true
            anchors.right: parent.right
            anchors.rightMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: ScreenRec.elapsedLabel
            color: root.recordStarted ? Theme.cream : Theme.dim
            font.family: Theme.font
            font.pixelSize: 10.5 * root.s
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }
    }

    Item {
        id: messageFace
        anchors.fill: parent
        visible: root.kind === "message"

        GlyphIcon {
            id: messageGlyph
            anchors.left: parent.left
            anchors.leftMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: 18 * root.s
            height: 18 * root.s
            visible: root.messageIcon.length > 0
            name: root.messageIcon
            color: Theme.cream
            stroke: 1.7
        }

        Text {
            anchors.left: messageGlyph.visible ? messageGlyph.right : parent.left
            anchors.leftMargin: messageGlyph.visible ? 10 * root.s : 14 * root.s
            anchors.right: parent.right
            anchors.rightMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            Accessible.ignored: true
            text: root.messageText
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 11.5 * root.s
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Rectangle {
            visible: root.messageProgress >= 0
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 14 * root.s
            anchors.rightMargin: 14 * root.s
            anchors.bottomMargin: 6 * root.s
            height: 3 * root.s
            radius: height / 2
            color: Theme.threadBg

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, root.messageProgress))
                height: parent.height
                radius: parent.radius
                color: Theme.vermLit
                Behavior on width { NumberAnimation { duration: Motion.fast } }
            }
        }
    }

    Item {
        id: workspaceRow
        anchors.fill: parent
        visible: root.kind === "workspace"

        Workspaces {
            id: wsIndicator
            anchors.centerIn: parent
            screenName: root.screenName
            s: root.s
            gap: 8 * root.s
            enabled: false
        }
    }
}
