
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "Singletons"
import "components"
import "components/desktop"
import "surfaces"
import "lib/waybar.js" as Waybar

ShellRoot {
    id: root

    property string openMon: ""
    property string openSurface: ""
    property string peekMon: ""

    //* Latest message OSD request (see the `osd` IPC below); the per-monitor
    //* OsdPopup picks it up when its monitor matches.
    property var osdRequest: null

    /** Every surface registered by Pill's loader table. */
    readonly property var surfaceNames: [
        "calendar", "weather", "launcher", "clipboard", "filetray", "emoji",
        "scratch", "wallpaper", "power", "media", "timer", "mixer", "sound",
        "link", "wifi", "bt", "battery", "recorder", "sysmon", "aiUsage",
        "utilities", "keybinds", "appearance", "appcat", "surfacestyles",
        "display", "modules", "waybarmodules", "theme", "accent", "glass", "fontcolor",
        "typography", "interface", "rightclick", "fontpicker", "update", "profile",
        "locksettings", "systemtools", "wallpapersettings"
    ]

    function surfaceExists(name) {
        return !!name && root.surfaceNames.indexOf(name) >= 0;
    }

    Binding {
        target: Sysmon
        property: "ambient"
        value: Flags.mainDisplay === "waybar" && Flags.waybarShowLoad
    }

    property int battNotifiedBelow: 100
    property bool fullBattNotified: false

    function battNote(urgency, summary, body) {
        battNoteProc.command = urgency.length > 0
            ? ["notify-send", "-a", "Battery", "-u", urgency, summary, body]
            : ["notify-send", "-a", "Battery", summary, body];
        battNoteProc.running = true;
    }

    function battCheck() {
        if (!Battery.present)
            return;
        if (!Battery.discharging || Battery.pct > 25) {
            root.battNotifiedBelow = 100;
            if (root.battRepeatTimer)
                root.battRepeatTimer.stop();
            return;
        }
        var levels = [[15, "critical"], [20, "normal"], [25, "normal"]];
        for (var i = 0; i < levels.length; i++) {
            if (Battery.pct <= levels[i][0] && levels[i][0] < root.battNotifiedBelow) {
                root.battNotifiedBelow = levels[i][0];
                var critical = levels[i][1] === "critical";
                root.battNote(critical ? "critical" : "normal",
                    critical ? "Battery critical" : "Low battery",
                    Battery.pct + "% remaining — plug in your charger"
                    + (critical ? " now." : " soon."));
                break;
            }
        }
        if (Battery.pct <= 15 && root.battRepeatTimer && !root.battRepeatTimer.running)
            root.battRepeatTimer.start();
    }

    function refresh() {
        Wm.refresh();
    }

    Component.onCompleted: {
        refresh();
        Devices.restore();
        void GameMode.active;
        root.battCheck();
        wallpaperBootProc.running = true;
    }

    Process {
        id: wallpaperBootProc
        command: ["bash", Config.hyprPath("scripts", "wallpaper.sh"), "init"]
    }

    Process {
        id: battNoteProc
    }

    Timer {
        id: battRepeatTimer
        interval: 10 * 60 * 1000
        repeat: true
        onTriggered: {
            if (!Battery.present || !Battery.discharging || Battery.pct > 15) {
                stop();
                return;
            }
            root.battNote("critical", "Battery critical",
                Battery.pct + "% remaining — plug in your charger now.");
        }
    }

    Connections {
        target: Battery
        function onPctChanged() { root.battCheck(); }
        function onDischargingChanged() { root.battCheck(); }
        function onFullChanged() {
            if (!Battery.present)
                return;
            if (Battery.full && !root.fullBattNotified) {
                root.fullBattNotified = true;
                root.battNote("normal", "Battery full",
                    Battery.pct + "% — you can unplug.");
            } else if (!Battery.full) {
                root.fullBattNotified = false;
            }
        }
    }

    Timer {
        interval: 2500
        running: true
        onTriggered: updatedToast.running = true
    }
    Process {
        id: updatedToast
        command: ["sh", "-c",
            "m=\"${XDG_STATE_HOME:-$HOME/.local/state}/atoll/updated\"; [ -f \"$m\" ] || exit 0; "
            + "b=$(cat \"$m\"); rm -f \"$m\"; "
            + "gdbus call --session --dest org.freedesktop.Notifications "
            + "--object-path /org/freedesktop/Notifications "
            + "--method org.freedesktop.Notifications.Notify "
            + "Update 0 '' 'Update installed' \"$b\" '[]' '{}' 5000 >/dev/null 2>&1"]
    }

    PanelWindow {
        id: inhibitWin
        visible: Flags.keepAwake
        implicitWidth: 1
        implicitHeight: 1
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "atoll-inhibit"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        anchors { top: true; left: true }
        IdleInhibitor { window: inhibitWin; enabled: Flags.keepAwake }
    }

    Process {
        running: Flags.keepAwake
        command: ["systemd-inhibit", "--what=idle:sleep", "--who=Atoll",
                  "--why=keep awake", "--mode=block", "sleep", "infinity"]
    }

    function toggleSurface(mon, surface) {
        if (surface === "dock") {
            root.close();
            DockState.requestSettings();
            return;
        }
        if (!root.surfaceExists(surface))
            return;
        if (!mon || mon.length === 0)
            mon = Wm.focusedScreenName();
        if (root.openMon === mon && root.openSurface === surface) {
            root.close();
            return;
        }
        root.openMon = mon;
        root.openSurface = surface;
    }

    function close() {
        root.openMon = "";
        root.openSurface = "";
    }

    function peek(mon) {
        const m = (mon && mon.length > 0) ? mon : Wm.focusedScreenName();
        root.peekMon = root.peekMon === m ? "" : m;
    }

    function fullscreenOn(name) {
        return Wm.fullscreenOn(name);
    }

    function dockBarShown(mon) {
        return Flags.dockEnabled && !root.fullscreenOn(mon) && !Flags.gameMode;
    }

    readonly property var dockLauncherPositions: [
        "center", "aboveDock", "topLeft", "topRight", "bottomLeft", "bottomRight"
    ]

    function normalizedDockLauncherPosition() {
        return root.dockLauncherPositions.indexOf(Flags.dockLauncherPosition) >= 0
            ? Flags.dockLauncherPosition : "center";
    }

    function dockClearance(screenHeight) {
        const sd = (screenHeight / 1080) * Flags.dockUiScale;
        return ((Flags.dockMinimal ? 58 : 68) + 4 * Flags.topGap + 12 * Flags.dockGap) * sd;
    }

    function dockLauncherOffsetX(win, panel, dockItem) {
        const pos = root.normalizedDockLauncherPosition();
        const margin = 20 * (dockItem ? dockItem.s : win.s);
        if (pos === "topLeft" || pos === "bottomLeft")
            return margin + panel.width / 2 - win.width / 2;
        if (pos === "topRight" || pos === "bottomRight")
            return win.width - margin - panel.width / 2 - win.width / 2;
        return 0;
    }

    function dockLauncherOffsetY(win, panel, dockItem) {
        const pos = root.normalizedDockLauncherPosition();
        const s = dockItem ? dockItem.s : win.s;
        const margin = 20 * s;
        const clear = root.dockBarShown(win.modelData.name) ? root.dockClearance(win.height) + 10 * s : margin;
        let cy = win.height / 2;
        if (pos === "topLeft" || pos === "topRight")
            cy = margin + panel.height / 2;
        else if (pos === "bottomLeft" || pos === "bottomRight")
            cy = win.height - clear - panel.height / 2;
        else if (pos === "aboveDock" && dockItem)
            cy = dockItem.y - dockItem.panelGap - panel.height / 2;
        return cy - win.height / 2;
    }

    // --- Desktop widgets -------------------------------------------------
    readonly property var deskSizes: ({
        clock: [240, 92], calendar: [232, 210], todo: [252, 216], notes: [244, 176],
        worldclock: [216, 190], visualizer: [320, 116], weather: [224, 92]
    })
    readonly property var deskTitles: ({
        clock: "Clock", calendar: "Calendar", todo: "To do", notes: "Notes",
        worldclock: "World clock", visualizer: "Visualizer", weather: "Weather"
    })
    readonly property string deskDefaultLayout: "clock=0.030,0.070;weather=0.640,0.070;calendar=0.800,0.070;worldclock=0.440,0.070;todo=0.030,0.480;notes=0.790,0.560;visualizer=0.360,0.800"

    function deskParse(str) {
        var out = [];
        var parts = (str || "").split(";");
        for (var i = 0; i < parts.length; i++) {
            var kv = parts[i].split("=");
            if (kv.length !== 2)
                continue;
            var xy = kv[1].split(",");
            if (xy.length !== 2)
                continue;
            var k = kv[0].trim();
            if (!root.deskSizes[k])
                continue;
            out.push({ k: k, x: parseFloat(xy[0]) || 0, y: parseFloat(xy[1]) || 0 });
        }
        return out;
    }

    function deskString(list) {
        return list.map(function (e) {
            return e.k + "=" + e.x.toFixed(3) + "," + e.y.toFixed(3);
        }).join(";");
    }

    function deskCommitPos(key, fx, fy) {
        var l = root.deskParse(Flags.desktopLayout);
        for (var i = 0; i < l.length; i++) {
            if (l[i].k === key) {
                l[i].x = fx;
                l[i].y = fy;
            }
        }
        Flags.desktopLayout = root.deskString(l);
    }

    function deskEntryOf(key) {
        var l = root.deskParse(Flags.desktopLayout);
        for (var i = 0; i < l.length; i++) {
            if (l[i].k === key)
                return l[i];
        }
        return null;
    }

    function deskRemove(key) {
        var l = root.deskParse(Flags.desktopLayout).filter(function (e) { return e.k !== key; });
        Flags.desktopLayout = root.deskString(l);
    }

    function deskCompFor(key) {
        switch (key) {
        case "calendar": return compCalendarW;
        case "todo": return compTodoW;
        case "notes": return compNotesW;
        case "worldclock": return compWorldW;
        case "visualizer": return compVizW;
        case "weather": return compWeatherW;
        default: return compClockW;
        }
    }

    Component { id: compClockW; ClockWidget {} }
    Component { id: compCalendarW; CalendarWidget {} }
    Component { id: compTodoW; TodoWidget {} }
    Component { id: compNotesW; NotesWidget {} }
    Component { id: compWorldW; WorldClockWidget {} }
    Component { id: compVizW; VisualizerWidget {} }
    Component { id: compWeatherW; WeatherWidget {} }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: deskWin
            required property var modelData
            readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
            readonly property var layout: root.deskParse(Flags.desktopLayout)
            property int dragCount: 0

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "atoll-desktop"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            anchors { top: true; bottom: true; left: true; right: true }
            visible: Flags.desktopWidgets

            mask: deskWin.dragCount > 0 ? fullDeskRegion : deskMaskRegion

            Region {
                id: fullDeskRegion
                x: 0
                y: 0
                width: deskWin.width
                height: deskWin.height
            }

            Region {
                id: deskMaskRegion

                Region {
                    readonly property var e: root.deskEntryOf("clock")
                    x: e ? e.x * deskWin.width : 0
                    y: e ? e.y * deskWin.height : 0
                    width: e ? root.deskSizes.clock[0] * deskWin.s : 0
                    height: e ? root.deskSizes.clock[1] * deskWin.s : 0
                }
                Region {
                    readonly property var e: root.deskEntryOf("calendar")
                    x: e ? e.x * deskWin.width : 0
                    y: e ? e.y * deskWin.height : 0
                    width: e ? root.deskSizes.calendar[0] * deskWin.s : 0
                    height: e ? root.deskSizes.calendar[1] * deskWin.s : 0
                }
                Region {
                    readonly property var e: root.deskEntryOf("todo")
                    x: e ? e.x * deskWin.width : 0
                    y: e ? e.y * deskWin.height : 0
                    width: e ? root.deskSizes.todo[0] * deskWin.s : 0
                    height: e ? root.deskSizes.todo[1] * deskWin.s : 0
                }
                Region {
                    readonly property var e: root.deskEntryOf("notes")
                    x: e ? e.x * deskWin.width : 0
                    y: e ? e.y * deskWin.height : 0
                    width: e ? root.deskSizes.notes[0] * deskWin.s : 0
                    height: e ? root.deskSizes.notes[1] * deskWin.s : 0
                }
                Region {
                    readonly property var e: root.deskEntryOf("worldclock")
                    x: e ? e.x * deskWin.width : 0
                    y: e ? e.y * deskWin.height : 0
                    width: e ? root.deskSizes.worldclock[0] * deskWin.s : 0
                    height: e ? root.deskSizes.worldclock[1] * deskWin.s : 0
                }
                Region {
                    readonly property var e: root.deskEntryOf("visualizer")
                    x: e ? e.x * deskWin.width : 0
                    y: e ? e.y * deskWin.height : 0
                    width: e ? root.deskSizes.visualizer[0] * deskWin.s : 0
                    height: e ? root.deskSizes.visualizer[1] * deskWin.s : 0
                }
                Region {
                    readonly property var e: root.deskEntryOf("weather")
                    x: e ? e.x * deskWin.width : 0
                    y: e ? e.y * deskWin.height : 0
                    width: e ? root.deskSizes.weather[0] * deskWin.s : 0
                    height: e ? root.deskSizes.weather[1] * deskWin.s : 0
                }
            }

            Item {
                anchors.fill: parent

                Repeater {
                    model: deskWin.layout

                    Loader {
                        required property var modelData
                        readonly property var sz: root.deskSizes[modelData.k] || [200, 120]
                        width: sz[0] * deskWin.s
                        height: sz[1] * deskWin.s
                        x: item ? item.fracX * deskWin.width : modelData.x * deskWin.width
                        y: item ? item.fracY * deskWin.height : modelData.y * deskWin.height
                        sourceComponent: root.deskCompFor(modelData.k)
                        onLoaded: {
                            item.s = Qt.binding(function () { return deskWin.s; });
                            item.screenW = Qt.binding(function () { return deskWin.width; });
                            item.screenH = Qt.binding(function () { return deskWin.height; });
                            item.title = root.deskTitles[modelData.k] || "";
                            item.widgetKey = modelData.k;
                            item.fracX = modelData.x;
                            item.fracY = modelData.y;
                            item.moved.connect(function (fx, fy) { root.deskCommitPos(modelData.k, fx, fy); });
                            item.closed.connect(function () { root.deskRemove(modelData.k); });
                            item.draggingChanged.connect(function () { deskWin.dragCount += item.dragging ? 1 : -1; });
                        }
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "atoll"
        function mixer(mon: string): void { root.toggleSurface(mon, "mixer"); }
        function sound(mon: string): void { root.toggleSurface(mon, "sound"); }
        function eq(): void { Sound.setEq(!Sound.eq); }
        function eqMode(name: string): void { Sound.pick(name); }
        function calendar(mon: string): void { root.toggleSurface(mon, "calendar"); }
        function launcher(mon: string): void {
            const m = (mon && mon.length > 0) ? mon : Wm.focusedScreenName();
            root.toggleSurface(m, "launcher");
        }
        function power(mon: string): void { root.toggleSurface(mon, "power"); }
        function notifications(mon: string): void { root.toggleSurface(mon, "link"); }
        function battery(mon: string): void { root.toggleSurface(mon, "battery"); }
        function recorder(mon: string): void { root.toggleSurface(mon, "recorder"); }
        function screenrec(mon: string): void { root.toggleSurface(mon, "recorder"); }
        function record(mon: string): void { root.toggleSurface(mon, "recorder"); }

        function quickRecord(mon: string): void {
            if (ScreenRec.recording) {
                ScreenRec.stop();
            } else if (ScreenRec.counting) {
                ScreenRec.cancel();
            } else if (ScreenRec.quickChoosing) {
                ScreenRec.quickChoosing = false;
                ScreenRec.quickScreenChoosing = false;
            } else {
                ScreenRec.quickMon = (mon && mon.length > 0) ? mon : Wm.focusedScreenName();
                ScreenRec.quickScreenChoosing = false;
                ScreenRec.quickChoosing = true;
            }
        }
        function gameMode(mon: string): void { Flags.gameMode = !Flags.gameMode; }
        function sysmon(mon: string): void { root.toggleSurface(mon, "sysmon"); }
        function system(mon: string): void { root.toggleSurface(mon, "sysmon"); }
        function clipboard(mon: string): void { root.toggleSurface(mon, "clipboard"); }
        function emoji(mon: string): void { root.toggleSurface(mon, "emoji"); }
        function scratch(mon: string): void { root.toggleSurface(mon, "scratch"); }
        function fileTray(mon: string): void { root.toggleSurface(mon, "filetray"); }
        function wallpaper(mon: string): void { root.toggleSurface(mon, "wallpaper"); }
        function utilities(mon: string): void { root.toggleSurface(mon, "utilities"); }
        function tools(mon: string): void { root.toggleSurface(mon, "utilities"); }

        function screenshot(mon: string): void {
            WifiShare.hide();
            root.close();
            Shot.region();
        }
        function screenshotScreen(mon: string): void {
            const m = (mon && mon.length > 0) ? mon : Wm.focusedScreenName();
            WifiShare.hide();
            root.close();
            Shot.screen(m);
        }
        function media(mon: string): void {
            if (Players.list.length > 0)
                root.toggleSurface(mon, "media");
        }
        function peek(mon: string): void { root.peek(mon); }
        function hide(): void {
            WifiShare.hide();
            root.close();
        }

        function wifiQr(mon: string): void {
            const m = (mon && mon.length > 0) ? mon : Wm.focusedScreenName();
            WifiShare.toggle(m, "");
        }

        /** Open or close the AI subscription usage surface. */
        function aiUsage(mon: string): void {
            const m = (mon && mon.length > 0) ? mon : Wm.focusedScreenName();
            root.toggleSurface(m, "aiUsage");
        }

        /**
         * Flash a message OSD: an icon name, one line of text and an optional
         * 0-100 progress bar. Draws over any open surface, for scripts and
         * keybinds: `qs ipc call atoll osd "" wifi "Connected" 50`.
         */
        function osd(mon: string, icon: string, message: string, progress: string): void {
            const m = (mon && mon.length > 0) ? mon : Wm.focusedScreenName();
            const p = (progress === undefined || progress === "") ? -1 : parseFloat(progress);
            root.osdRequest = {
                mon: m,
                icon: icon || "",
                message: message || "",
                progress: isNaN(p) ? -1 : Math.max(0, Math.min(1, p / 100)),
                seq: (root.osdRequest ? root.osdRequest.seq : 0) + 1
            };
        }

        function unloadAll(): void { Surfaces.unloadClosed(); }

        function page(mon: string, name: string): void {
            if (name === "dock") {
                root.toggleSurface(mon, name);
                return;
            }
            if (!root.surfaceExists(name))
                return;
            root.toggleSurface(mon, name);
        }

        function minimizeWindow(addr: string): void {
            Wm.minimizeWindow(addr);
        }
        function restoreWindow(arg: string): void {
            Wm.restoreWindow(arg);
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: reserve
            required property var modelData
            readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
            readonly property real topGap: 8 * Flags.topGap * s
            readonly property real restFaceH: 44 * s
            readonly property real barH: (Flags.mainDisplay === "waybar"
                ? Waybar.heightPx(Flags.waybarHeight) : 38) * s

            readonly property real reservedH: (Flags.mainDisplay === "strip" || Flags.mainDisplay === "waybar")
                ? Math.max(barH, barH + 6 * s - 12 * (1 - Flags.appGap) * s)
                : Math.max(0, restFaceH + topGap - 12 * (1 - Flags.appGap) * s)

            readonly property real gameBarH: (Flags.mainDisplay === "waybar"
                ? Waybar.heightPx(Flags.waybarHeight) : 34) * s

            readonly property bool monFullscreen: root.fullscreenOn(modelData.name)
            readonly property real bandH: monFullscreen ? 0 : (Flags.gameMode ? gameBarH : (Flags.autoHide ? 0 : reservedH))

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: bandH
            aboveWindows: true

            anchors { top: true; left: true; right: true }
            implicitHeight: bandH

            mask: emptyReserve
            Region { id: emptyReserve }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: dockReserve
            required property var modelData
            readonly property real s: modelData ? (modelData.height / 1080) * Flags.dockUiScale : 1
            readonly property real dockH: (Flags.dockMinimal ? 58 : 68) * s
            readonly property real dockLip: 4 * Flags.topGap * s
            readonly property real dockAir: 12 * Flags.dockGap * s
            readonly property real reservedH: dockH + dockLip + dockAir

            readonly property bool barShown: root.dockBarShown(modelData.name)

            readonly property real bandH: (barShown && !Flags.dockAutoHide && !DockState.empty) ? reservedH : 0

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: bandH
            aboveWindows: true

            anchors { bottom: true; left: true; right: true }
            implicitHeight: bandH

            mask: emptyDockReserve
            Region { id: emptyDockReserve }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: overlay
            required property var modelData
            readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
            readonly property real topGap: 8 * Flags.topGap * s
            readonly property string surface: root.openMon === modelData.name ? root.openSurface : ""
            readonly property bool surfaceOpen: surface.length > 0
            readonly property bool qrHere: WifiShare.open && WifiShare.monitor === modelData.name
            readonly property bool modal: surfaceOpen || qrHere || pill.held || pill.quickChoosing || pill.expandLatch || pickerHere
            property bool hoverSuppress: false

            Timer {
                id: hoverSuppressTimer
                interval: 180
                onTriggered: {
                    overlay.hoverSuppress = false;
                    pill.hovered = false;
                    pill.hoverLatch = false;
                    pill.expandLatch = false;
                }
            }

            readonly property bool pickerHere: Selector.open && Selector.owner === ("pill:" + modelData.name)

            readonly property bool monFullscreen: root.fullscreenOn(modelData.name)

            onMonFullscreenChanged: if (monFullscreen) {
                if (root.openMon === modelData.name) root.close();
                if (root.peekMon === modelData.name) root.peekMon = "";
                pill.pinned = false;
                pill.expandLatch = false;
                Notifs.clearPopups();
            }

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: ((surfaceOpen || qrHere || pill.quickChoosing || pickerHere)) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.namespace: "atoll"

            anchors { top: true; left: true; right: true; bottom: true }

            mask: qrHere ? fullRegion : (monFullscreen ? hiddenRegion : (modal && !FileTray.dragging ? fullRegion : (pill.mode === "game" ? pillRegion : (pill.waybar && pill.toastActive ? toastRegion : (Flags.autoHide ? (pill.revealSession || pill.transientLive ? revealPillRegion : (pill.expanded ? pillRegion : revealRegion)) : pillRegion)))))
            Region { id: hiddenRegion }

            Region {
                id: revealRegion
                readonly property real revealW: pill.waybar ? overlay.width
                    : (pill.stripBar ? Math.max(420 * pill.s, pill.stripFaceW) : 420 * pill.s)
                readonly property real revealH: 10 * pill.s
                x: Math.max(0, overlay.width / 2 - revealW / 2)
                y: 0
                width: revealW
                height: revealH
            }
            Region {
                id: pillRegion
                Region {
                    x: pill.x + pill.hitA.x
                    y: pill.y + pill.hitA.y
                    width: pill.hitA.w
                    height: pill.hitA.h
                }
                Region {
                    x: pill.x + pill.hitB.x
                    y: pill.y + pill.hitB.y
                    width: pill.hitB.w
                    height: pill.hitB.h
                }
                Region {
                    x: pill.x + pill.hitC.x
                    y: pill.y + pill.hitC.y
                    width: pill.hitC.w
                    height: pill.hitC.h
                }
                Region {
                    x: pill.x + pill.hitDrawer.x
                    y: pill.y + pill.hitDrawer.y
                    width: pill.hitDrawer.w
                    height: pill.hitDrawer.h
                }
            }

            Region {
                id: revealPillRegion
                x: revealRegion.x
                y: revealRegion.y
                width: revealRegion.width
                height: revealRegion.height

                Region {
                    x: pill.x + pill.hitA.x
                    y: pill.y + pill.hitA.y
                    width: pill.hitA.w
                    height: pill.hitA.h
                }
                Region {
                    x: pill.x + pill.hitB.x
                    y: pill.y + pill.hitB.y
                    width: pill.hitB.w
                    height: pill.hitB.h
                }
                Region {
                    x: pill.x + pill.hitC.x
                    y: pill.y + pill.hitC.y
                    width: pill.hitC.w
                    height: pill.hitC.h
                }
                Region {
                    x: pill.x + pill.hitDrawer.x
                    y: pill.y + pill.hitDrawer.y
                    width: pill.hitDrawer.w
                    height: pill.hitDrawer.h
                }
            }

            Region {
                id: toastRegion

                Region {
                    x: pill.x + pill.hitA.x
                    y: pill.y + pill.hitA.y
                    width: pill.hidden ? 0 : pill.hitA.w
                    height: pill.hidden ? 0 : pill.hitA.h
                }
                Region {
                    x: pill.x + pill.hitB.x
                    y: pill.y + pill.hitB.y
                    width: pill.hidden ? 0 : pill.hitB.w
                    height: pill.hidden ? 0 : pill.hitB.h
                }
                Region {
                    x: pill.x + pill.hitC.x
                    y: pill.y + pill.hitC.y
                    width: pill.hidden ? 0 : pill.hitC.w
                    height: pill.hidden ? 0 : pill.hitC.h
                }
                Region {
                    x: pill.x + pill.hitDrawer.x
                    y: pill.y + pill.hitDrawer.y
                    width: pill.hidden ? 0 : pill.hitDrawer.w
                    height: pill.hidden ? 0 : pill.hitDrawer.h
                }
                Region {
                    x: revealRegion.x
                    y: revealRegion.y
                    width: revealRegion.width
                    height: revealRegion.height
                }
                Region {
                    x: pill.x + pill.toastX
                    y: pill.y + pill.toastScreenY
                    width: pill.toastCardW
                    height: pill.toastCardH
                }
            }
            Region {
                id: fullRegion
                width: overlay.width
                height: overlay.height
            }

            MouseArea {
                anchors.fill: parent
                enabled: overlay.modal
                acceptedButtons: Qt.AllButtons
                onPressed: (mouse) => {
                    if (pill.quickChoosing) {
                        ScreenRec.quickChoosing = false;
                        ScreenRec.quickScreenChoosing = false;
                    } else if (overlay.surfaceOpen) {
                        const insideBar = pill.hitAt(mouse.x - pill.x, mouse.y - pill.y);
                        const insidePopup = pill.waybar
                            && mouse.x >= pill.waybarPopupX && mouse.x <= pill.waybarPopupX + pill.waybarPopupW
                            && mouse.y >= pill.waybarPopupY && mouse.y <= pill.waybarPopupY + pill.waybarPopupH;
                        const fx = pill.launcherCardX;
                        const fy = pill.launcherCardY;
                        const insideFloat = pill.launcherFloating
                            && mouse.x >= fx && mouse.x <= fx + pill.launcherCardW
                            && mouse.y >= fy && mouse.y <= fy + pill.launcherCardH;
                        if (!insideBar && !insidePopup && !insideFloat) {
                            root.close();
                            overlay.hoverSuppress = true;
                            hoverSuppressTimer.restart();
                            pill.hovered = false;
                            pill.hoverLatch = false;
                            pill.expandLatch = false;
                        } else if (pill.waybar && insidePopup && mouse.y <= pill.waybarPopupY + 40 * pill.s)
                            pill.surfaceBack();
                        else if (!pill.waybar && !insideFloat && insideBar && mouse.y <= pill.y + 40 * pill.s)
                            pill.surfaceBack();
                        else if (pill.waybar && insideBar) {
                            pill.closeWaybarDrawer();
                            root.close();
                        }
                    } else {
                        if (pill.waybarDrawer) {
                            pill.closeWaybarDrawer();
                        } else {
                            pill.pinned = false;
                            pill.expandLatch = false;
                            root.peekMon = "";
                        }
                    }
                }
            }

            Connections {
                target: Flags
                function onAutoHideChanged() {
                    if (!Flags.autoHide) {
                        pill.revealSession = false;
                        pill.hovered = false;
                        pill.hoverLatch = false;
                    } else {
                        pill.pinned = false;
                    }
                }
            }

            FocusScope {
                id: focusScope
                anchors.fill: parent
                focus: overlay.surfaceOpen || pill.quickChoosing || overlay.pickerHere

                HoverHandler {
                    enabled: !overlay.surfaceOpen && !pill.pinned && !overlay.hoverSuppress
                    readonly property bool inHoverZone: {
                        const p = point.position;
                        if (pill.hitAt(p.x - pill.x, p.y - pill.y))
                            return true;
                        return Flags.autoHide
                            && p.x >= revealRegion.x && p.x <= revealRegion.x + revealRegion.width
                            && p.y >= revealRegion.y && p.y <= revealRegion.y + revealRegion.height;
                    }
                    function sync() {
                        if (enabled)
                            pill.hovered = hovered && inHoverZone;
                    }
                    onHoveredChanged: sync()
                    onPointChanged: sync()
                }
                Keys.onEscapePressed: {
                    if (Selector.open) {
                        Selector.close();
                    } else if (pill.wallpaperMenuOpen) {
                        pill.wallpaperMenuClose();
                    } else if (pill.quickChoosing) {
                        pill.quickBack();
                    } else {
                        root.close();
                        overlay.hoverSuppress = true;
                        hoverSuppressTimer.restart();
                        pill.hovered = false;
                        pill.hoverLatch = false;
                        pill.expandLatch = false;
                    }
                }
                Keys.onUpPressed: (e) => {
                    if (Selector.open) { Selector.move(-1); e.accepted = true; }
                    else if (pill.quickChoosing) { pill.quickMove(-1); e.accepted = true; }
                    else if (pill.wallpaperMenuOpen) { pill.wallpaperMenuMove(-1); e.accepted = true; }
                    else if (pill.fileTrayOpen) { pill.fileTrayMove(-1); e.accepted = true; }
                    else e.accepted = pill.mixerStep(1) || pill.recorderStep(5) || pill.settingsMove(-1);
                }
                Keys.onDownPressed: (e) => {
                    if (Selector.open) { Selector.move(1); e.accepted = true; }
                    else if (pill.quickChoosing) { pill.quickMove(1); e.accepted = true; }
                    else if (pill.wallpaperMenuOpen) { pill.wallpaperMenuMove(1); e.accepted = true; }
                    else if (pill.fileTrayOpen) { pill.fileTrayMove(1); e.accepted = true; }
                    else e.accepted = pill.mixerStep(-1) || pill.recorderStep(-5) || pill.settingsMove(1);
                }
                Keys.onLeftPressed: (e) => {
                    if (Selector.open) { Selector.move(-1); e.accepted = true; }
                    else if (pill.quickChoosing) { pill.quickMove(-1); e.accepted = true; }
                    else if (pill.wallpaperMenuOpen) { e.accepted = true; }
                    else if (pill.mixerOpen) { pill.mixerFocusMove(-1); e.accepted = true; }
                    else if (pill.wallpaperOpen) { pill.wallpaperMove(-1); e.accepted = true; }
                    else if (pill.fileTrayOpen) { pill.fileTrayMove(-1); e.accepted = true; }
                    else if (pill.powerOpen) { pill.powerMove(-1); e.accepted = true; }
                    else if (pill.recorderOpen) { e.accepted = pill.recorderStep(-5); }
                    else if (pill.settingsLike) { pill.settingsAdjust(-1); e.accepted = true; }
                }
                Keys.onRightPressed: (e) => {
                    if (Selector.open) { Selector.move(1); e.accepted = true; }
                    else if (pill.quickChoosing) { pill.quickMove(1); e.accepted = true; }
                    else if (pill.wallpaperMenuOpen) { e.accepted = true; }
                    else if (pill.mixerOpen) { pill.mixerFocusMove(1); e.accepted = true; }
                    else if (pill.wallpaperOpen) { pill.wallpaperMove(1); e.accepted = true; }
                    else if (pill.fileTrayOpen) { pill.fileTrayMove(1); e.accepted = true; }
                    else if (pill.powerOpen) { pill.powerMove(1); e.accepted = true; }
                    else if (pill.recorderOpen) { e.accepted = pill.recorderStep(5); }
                    else if (pill.settingsLike) { pill.settingsAdjust(1); e.accepted = true; }
                }

                Keys.onPressed: (e) => {
                    if (Selector.open) {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                            if (!e.isAutoRepeat) Selector.activate();
                            e.accepted = true;
                        }
                        return;
                    }
                    if (pill.quickChoosing) {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                            if (!e.isAutoRepeat) pill.quickActivate();
                            e.accepted = true;
                        }
                        return;
                    }
                    if (pill.wallpaperMenuOpen) {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                            if (!e.isAutoRepeat) pill.wallpaperMenuPick();
                            e.accepted = true;
                        } else if (e.text.length === 1) {
                            e.accepted = true;
                        }
                        return;
                    }
                    if (pill.wallpaperWh && !pill.wallpaperWhTyping) {
                        if (e.key === Qt.Key_Backspace) {
                            pill.wallpaperWhBackspace();
                            e.accepted = true;
                            return;
                        }
                        if (e.text.length === 1 && e.text > " ") {
                            pill.wallpaperWhType(e.text);
                            e.accepted = true;
                            return;
                        }
                    }
                    if (pill.wallpaperOpen && !pill.wallpaperSearching && !pill.wallpaperWh
                        && e.text.length === 1 && e.text > " ") {
                        pill.wallpaperType(e.text);
                        e.accepted = true;
                        return;
                    }
                    if (e.key !== Qt.Key_Return && e.key !== Qt.Key_Enter && e.key !== Qt.Key_Space)
                        return;
                    if (pill.wallpaperOpen) {
                        if (!e.isAutoRepeat) pill.wallpaperActivate();
                        e.accepted = true;
                    } else if (pill.fileTrayOpen) {
                        if (!e.isAutoRepeat) pill.fileTrayActivate();
                        e.accepted = true;
                    } else if (pill.powerOpen) {
                        if (!e.isAutoRepeat) pill.powerPress();
                        e.accepted = true;
                    } else if (pill.settingsLike) {
                        if (!e.isAutoRepeat) pill.settingsActivate();
                        e.accepted = true;
                    }
                }
                Keys.onReleased: (e) => {
                    if (e.isAutoRepeat)
                        return;
                    if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space)
                        && pill.powerOpen) {
                        pill.powerRelease();
                        e.accepted = true;
                    }
                }

                DropArea {
                    id: stripDrop
                    width: (pill.stripBar || pill.waybar) ? Math.max(420 * overlay.s, pill.width) : 420 * overlay.s
                    height: 8 * overlay.s
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    enabled: Flags.autoHide && !pill.surfaceOpen && !pill.quickChoosing
                        && !pill.quickCounting && !Flags.gameMode
                    visible: enabled
                    keys: ["text/uri-list"]
                    onEntered: (drag) => {
                        drag.acceptProposedAction();
                        pill.revealSession = true;
                        pill.dropEntered(drag.urls, false);
                    }
                    onExited: {
                        pill.dropExited();
                        pill.revealSession = false;
                    }
                    onDropped: (drop) => {
                        drop.acceptProposedAction();
                        pill.dropDropped(drop.urls);
                        pill.revealSession = false;
                    }
                }

                Pill {
                    id: pill
                    anchors.top: parent.top
                    anchors.topMargin: (pill.stripBar || pill.waybar || pill.mode === "game") ? 0 : overlay.topGap
                    anchors.horizontalCenter: parent.horizontalCenter

                    Behavior on anchors.topMargin {
                        NumberAnimation {
                            duration: Motion.pillMorph
                            easing.type: Motion.pillEase
                            easing.bezierCurve: Motion.morphCurve
                        }
                    }
                    s: overlay.s
                    screenName: overlay.modelData.name
                    barWindow: overlay
                    surface: overlay.surface
                    forcePinned: root.peekMon === overlay.modelData.name

                    opacity: (overlay.monFullscreen && !pill.transientLive) ? 0 : 1
                    Behavior on opacity {
                        NumberAnimation {
                            duration: Motion.pillMorph
                            easing.type: Motion.pillEase
                            easing.bezierCurve: Motion.morphCurve
                        }
                    }
                    transform: Translate {
                        y: ((overlay.monFullscreen && !pill.transientLive) || pill.hidden) ? -(pill.height + overlay.topGap) : 0
                        Behavior on y {
                            NumberAnimation {
                                duration: Motion.pillMorph
                                easing.type: Motion.pillEase
                                easing.bezierCurve: Motion.morphCurve
                            }
                        }
                    }

                    onRequestSurface: (name) => root.toggleSurface(overlay.modelData.name, name)
                    onRequestClose: root.close()
                }

                OsdPopup {
                    id: osdPopup

                    /**
                     * Where the capsule lives (Interface > OSD position). The
                     * pill now stays visible while the OSD runs, so a top OSD
                     * sits below it instead of taking its place - except while
                     * the pill is retracted, when it slots into the gap.
                     */
                    readonly property string place: Flags.osdPosition || "top"
                    readonly property bool atTop: place.indexOf("top") === 0
                    readonly property bool atRight: place.indexOf("Right") > 0

                    y: atTop
                        ? ((pill.stripBar || pill.mode === "game") ? pill.restH + 8 * overlay.s
                            : (pill.waybar ? (pill.hidden ? 12 * overlay.s : pill.waybarPopupYBase)
                                : overlay.topGap + (pill.hidden ? 0 : pill.restH + 8 * overlay.s)))
                        : parent.height - height - 26 * overlay.s
                    Behavior on y {
                        NumberAnimation {
                            duration: Motion.pillMorph
                            easing.type: Motion.pillEase
                            easing.bezierCurve: Motion.morphCurve
                        }
                    }
                    x: atRight ? parent.width - width - 26 * overlay.s : (parent.width - width) / 2
                    s: overlay.s
                    screenName: overlay.modelData.name
                    expanded: pill.expanded
                    workspaceFlash: !pill.waybar || pill.hidden
                    suppressed: overlay.surfaceOpen || pill.held || pill.osdHardSuppressed
                    hardSuppressed: pill.osdHardSuppressed
                }

                Connections {
                    target: root
                    function onOsdRequestChanged() {
                        const r = root.osdRequest;
                        if (!r || r.mon !== overlay.modelData.name)
                            return;
                        osdPopup.flashMessage(r.icon, r.message, r.progress);
                    }
                }

                StopSelector {
                    anchors.fill: parent
                    s: overlay.s
                    active: overlay.pickerHere
                }
                WifiQrOverlay {
                    anchors.fill: parent
                    z: 6500
                    s: overlay.s
                    screenName: overlay.modelData.name
                    iface: WifiShare.iface
                    active: WifiShare.open && WifiShare.monitor === overlay.modelData.name
                }
            }

            Connections {
                target: WifiShare
                function onOpenChanged() {
                    if (!WifiShare.open && WifiShare.monitor === overlay.modelData.name)
                        focusScope.forceActiveFocus();
                }
            }

            onSurfaceOpenChanged: if (surfaceOpen) focusScope.forceActiveFocus()
            onPickerHereChanged: if (pickerHere) focusScope.forceActiveFocus()

            Connections {
                target: pill
                function onQuickChoosingChanged() {
                    if (pill.quickChoosing)
                        focusScope.forceActiveFocus();
                }
                function onWallpaperSearchingChanged() {
                    if (!pill.wallpaperSearching && overlay.surfaceOpen)
                        focusScope.forceActiveFocus();
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: dockWin
            required property var modelData
            readonly property real s: modelData ? (modelData.height / 1080) * Flags.dockUiScale : 1
            readonly property real dockLip: 4 * Flags.topGap * s
            readonly property string surface: root.openMon === modelData.name ? root.openSurface : ""
            readonly property bool surfaceOpen: surface.length > 0
            property string dockSurface: "dockSettings"
            property bool dockPanelAlive: dock.settingsOpen

            readonly property bool pickerHere: Selector.open && Selector.owner === ("dock:" + modelData.name)

            readonly property bool suppressed: !root.dockBarShown(modelData.name)

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: (dock.settingsOpen || dockWin.pickerHere || (dockWin.dockPanelAlive && dockWin.dockSurface === "dockLauncher")) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.namespace: "atoll-dock"

            anchors { top: true; left: true; right: true; bottom: true }

            mask: (dockWin.pickerHere || dockWin.dockPanelAlive)
                ? dockFullRegion
                : (suppressed || dock.empty ? dockHiddenRegion
                    : (Flags.dockAutoHide ? ((dock.revealSession || dock.hovered) ? dockRevealUnion : dockRevealRegion)
                        : (dock.hovered || dock.previewOpen ? dockPopBand : dockRegion)))

            Region { id: dockHiddenRegion }

            Region {
                id: dockFullRegion
                width: dockWin.width
                height: dockWin.height
            }

            Region {
                id: dockRevealRegion
                readonly property real revealW: dock.width + 12 * dock.s
                readonly property real revealH: 10 * dock.s
                x: Math.max(0, dockWin.width / 2 - revealW / 2)
                y: dockWin.height - revealH
                width: revealW
                height: dockWin.height - y
            }

            Region {
                id: dockRegion
                x: dock.x
                y: dock.y
                width: dock.width
                height: dock.height
            }

            Region {
                id: dockPopBand
                readonly property bool deep: dock.previewOpen
                readonly property real bandH: (deep ? 190 : 44) * dock.s
                readonly property real sideW: (deep ? 100 : 6) * dock.s
                x: Math.max(0, dock.x - sideW)
                y: Math.max(0, dock.y - bandH)
                width: dock.width + sideW * 2
                height: bandH + dock.height
            }

            Region {
                id: dockRevealUnion
                x: dockRevealRegion.x
                y: dockRevealRegion.y
                width: dockRevealRegion.width
                height: dockRevealRegion.height

                Region {
                    x: dockPopBand.x
                    y: dockPopBand.y
                    width: dockPopBand.width
                    height: dockPopBand.height
                }
            }

            DockBar {
                id: dock

                onRequestDockLauncher: {
                    if (dockWin.dockPanelAlive && dockWin.dockSurface === "dockLauncher") {
                        dock.closeSettings()
                        dock.launcherOpen = false
                        dockWin.dockPanelAlive = false
                        dock.settingsOpen = false
                        dockWin.dockSurface = "dockSettings"
                    } else {
                        dockWin.dockSurface = "dockLauncher"
                        dockWin.dockPanelAlive = true
                        dock.launcherOpen = true
                        dock.settingsOpen = false
                    }
                }

                onRequestLauncherDismiss: {
                    if (dockWin.dockPanelAlive && dockWin.dockSurface === "dockLauncher") {
                        dock.launcherOpen = false
                        dockWin.dockPanelAlive = false
                        dockWin.dockSurface = "dockSettings"
                    }
                }

                z: 250
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: dockWin.dockLip
                s: dockWin.s
                suppressed: suppressed
                screenName: dockWin.modelData.name

                transform: Translate {
                    y: dock.hidden || dock.empty || suppressed ? dock.height + dockWin.dockLip : 0
                    Behavior on y {
                        NumberAnimation {
                            duration: Motion.dockMorph
                            easing.type: Motion.dockEase
                            easing.bezierCurve: Motion.morphCurve
                        }
                    }
                }
            }

            Component {
                id: compDockSettings
                DockSettingsSub {
                    s: dock.s
                    pal: dock.dockPal
                    pickerKey: "dock:" + dockWin.modelData.name
                    open: dock.settingsOpen
                    onRequestClose: dock.closeSettings()
                    onRequestSurface: (name) => dockWin.dockSurface = name
                }
            }

            Component {
                id: compDockBehavior
                DockBehavior {
                    s: dock.s
                    pal: dock.dockPal
                    pickerKey: "dock:" + dockWin.modelData.name
                    open: dock.settingsOpen
                    onRequestClose: dock.closeSettings()
                    onRequestSurface: (name) => dockWin.dockSurface = name
                }
            }

            Component {
                id: compDockAppearance
                DockAppearance {
                    s: dock.s
                    pal: dock.dockPal
                    pickerKey: "dock:" + dockWin.modelData.name
                    open: dock.settingsOpen
                    onRequestClose: dock.closeSettings()
                    onRequestSurface: (name) => dockWin.dockSurface = name
                }
            }

            Component {
                id: compDockApps
                DockApps {
                    s: dock.s
                    pal: dock.dockPal
                    pickerKey: "dock:" + dockWin.modelData.name
                    open: dock.settingsOpen
                    onRequestClose: dock.closeSettings()
                    onRequestSurface: (name) => dockWin.dockSurface = name
                }
            }

            Component {
                id: compDockMotion
                DockMotion {
                    s: dock.s
                    pal: dock.dockPal
                    pickerKey: "dock:" + dockWin.modelData.name
                    open: dock.settingsOpen
                    onRequestClose: dock.closeSettings()
                    onRequestSurface: (name) => dockWin.dockSurface = name
                }
            }

            Component {
                id: compDockLauncher
                DockAppLauncher {
                    s: dock.s
                    pal: dock.dockPal
                    introDir: (Flags.dockLauncherPosition === "topLeft" || Flags.dockLauncherPosition === "topRight") ? -1 : 1
                    open: dockWin.dockPanelAlive && dockWin.dockSurface === "dockLauncher"
                    onRequestClose: {
                        dock.closeSettings()
                        dock.launcherOpen = false
                        dockWin.dockPanelAlive = false
                        dock.settingsOpen = false
                        dockWin.dockSurface = "dockSettings"
                    }
                }
            }


            Loader {
                id: dockPanel
                active: dockWin.dockPanelAlive && dockWin.dockSurface !== "dockLauncher"
                visible: active
                z: 200
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: dock.top
                anchors.bottomMargin: dock.panelGap

                sourceComponent: {
                    switch (dockWin.dockSurface) {
                    case "dockBehavior": return compDockBehavior;
                    case "dockAppearance": return compDockAppearance;
                    case "dockApps": return compDockApps;
                    case "dockMotion": return compDockMotion;
                    default: return compDockSettings;
                    }
                }
            }

            Loader {
                id: dockLauncherPanel
                active: dockWin.dockPanelAlive && dockWin.dockSurface === "dockLauncher"
                visible: active
                z: 250
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenterOffset: root.dockLauncherOffsetX(dockWin, dockLauncherPanel, dock)
                anchors.verticalCenterOffset: root.dockLauncherOffsetY(dockWin, dockLauncherPanel, dock)
                sourceComponent: compDockLauncher
            }

            MouseArea {
                z: -1
                anchors.fill: parent
                visible: dockWin.dockPanelAlive
                onClicked: {
                    if (dockWin.dockSurface === "dockLauncher") {
                        dock.launcherOpen = false;
                        dockWin.dockPanelAlive = false;
                        dockWin.dockSurface = "dockSettings";
                    } else {
                        dock.closeSettings();
                    }
                }
            }

            HoverHandler {
                enabled: !suppressed || dock.settingsOpen

                onHoveredChanged: {
                    if (enabled)
                        dock.hovered = hovered;
                }
            }

            Connections {
                target: Flags
                function onDockAutoHideChanged() {
                    if (!Flags.dockAutoHide) {
                        dock.revealSession = false;
                        dock.hovered = false;
                    }
                }
                function onDockEnabledChanged() {
                    if (!Flags.dockEnabled) {
                        dock.revealSession = false;
                        dock.hovered = false;
                    }
                }
            }

            Connections {
                target: dock
                function onSettingsOpenChanged() {
                    if (dock.settingsOpen) {
                        dockWin.dockSurface = "dockSettings";
                        dockWin.dockPanelAlive = true;
                        dockCloseTimer.stop();
                    } else if (dockWin.dockPanelAlive && dockWin.dockSurface !== "dockLauncher") {
                        dockCloseTimer.restart();
                    } else if (dockWin.dockPanelAlive && dockWin.dockSurface === "dockLauncher" && !dock.settingsOpen) {
                    }
                }
            }

            Timer {
                id: dockCloseTimer
                interval: Math.max(80, Motion.dockMorph + 40)
                onTriggered: {
                    dockWin.dockPanelAlive = false;
                    dockWin.dockSurface = "dockSettings";
                }
            }

            FocusScope {
                id: dockPicker

                z: 300
                anchors.fill: parent
                focus: dockWin.pickerHere

                Keys.onEscapePressed: Selector.close()
                Keys.onUpPressed: (e) => {
                    Selector.move(-1);
                    e.accepted = true;
                }
                Keys.onDownPressed: (e) => {
                    Selector.move(1);
                    e.accepted = true;
                }
                Keys.onLeftPressed: (e) => {
                    Selector.move(-1);
                    e.accepted = true;
                }
                Keys.onRightPressed: (e) => {
                    Selector.move(1);
                    e.accepted = true;
                }
                Keys.onPressed: (e) => {
                    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                        if (!e.isAutoRepeat)
                            Selector.activate();
                        e.accepted = true;
                    }
                }

                StopSelector {
                    anchors.fill: parent
                    s: dockWin.s
                    active: dockWin.pickerHere
                }
            }

            onPickerHereChanged: if (dockWin.pickerHere) dockPicker.forceActiveFocus()
        }
    }
}
