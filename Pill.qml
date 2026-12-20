pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import "Singletons"
import "components"
import "surfaces"
import "lib/cycle.js" as Cycle
import "lib/waybar.js" as Waybar

Item {
    id: pill

    property real s: 1
    property string screenName: ""
    property var barWindow
    property string surface: ""

    readonly property string pickerKey: "pill:" + screenName

    property string prevSurface: ""

    readonly property real unloadS: (Flags.memorySaver ? Math.max(10, Flags.unloadSec) : 1e12)
    readonly property var unloadIdleMs: ({
        wallpaper:   unloadS * 1000,
        mixer:       unloadS * 1000,
        sound:       unloadS * 1000,
        clipboard:   unloadS * 2 * 1000,
        media:       unloadS * 2 * 1000,
        recorder:    unloadS * 2 * 1000,
        calendar:    unloadS * 2 * 1000,
        default:     unloadS * 1000
    })

    readonly property int unloadKeepMax: 4

    property var closedAt: ({})

    onSurfaceChanged: {
        if (pill.surface.length > 0 && pill.surface !== "launcher") {
            launcherFloatCloseTimer.stop();
            pill.launcherFloatLatch = false;
            pill.launcherFloatClosing = false;
        }
        if (pill.prevSurface.length > 0 && pill.prevSurface !== pill.surface)
            pill.scheduleUnload(pill.prevSurface);
        pill.prevSurface = pill.surface;
        if (pill.waybar && pill.surface.length > 0) {
            if (!pill.waybarAnchorPending) {
                pill.waybarPopupAnchor = null;
                pill.waybarPopupAlign = "center";
            }
            pill.surfaceItem(pill.surface);
            pill.hoverLatch = false;
            pill.expandLatch = false;
        }
        pill.waybarAnchorPending = false;
        if (pill.surface.length > 0) {
            if (waybarPopupClearTimer) waybarPopupClearTimer.stop();
            pill.waybarPopupName = pill.surface;
        } else if (pill.waybar) {
            // Keep the popup geometry until the fade-out finishes; clearing
            // it now would snap surfaceHost back to pill size at the top
            // edge for the rest of the animation (black flicker strip).
            if (waybarPopupClearTimer) waybarPopupClearTimer.restart();
        }
    }

    Timer {
        id: waybarPopupClearTimer
        interval: Math.max(1, Motion.pillStandard) + 40
        onTriggered: {
            pill.waybarPopupName = "";
            pill.waybarPopupAnchor = null;
            pill.waybarPopupAlign = "right";
        }
    }

    Component.onCompleted: Surfaces.register(pill)

    property bool hovered: false
    property bool revealSession: false
    property bool pinned: false
    property bool forcePinned: false
    property bool expandLatch: false

    readonly property bool held: pinned || forcePinned
    readonly property bool mixerOpen: surface === "mixer"
    readonly property bool soundOpen: surface === "sound"
    readonly property bool calendarOpen: surface === "calendar"
    readonly property bool launcherOpen: surface === "launcher"
    readonly property string launcherPlace: {
        const v = Flags.launcherPosition;
        return ["auto", "topLeft", "topRight", "center",
                "bottomLeft", "bottomCenter", "bottomRight"].indexOf(v) >= 0 ? v : "auto";
    }
    property bool launcherFloatLatch: false
    property bool launcherFloatClosing: false
    readonly property bool launcherFloating: ((launcherOpen && launcherPlace !== "auto") || launcherFloatLatch) && !waybar

    onLauncherOpenChanged: {
        if (launcherOpen) {
            launcherFloatCloseTimer.stop();
            launcherFloatClosing = false;
            launcherFloatLatch = launcherPlace !== "auto" && !waybar;
        } else if (launcherFloatLatch) {
            launcherFloatClosing = true;
            launcherFloatCloseTimer.restart();
        }
    }
    onLauncherPlaceChanged: {
        if (launcherOpen && !waybar) {
            launcherFloatCloseTimer.stop();
            launcherFloatClosing = false;
            launcherFloatLatch = launcherPlace !== "auto";
        }
    }
    onWaybarChanged: {
        if (waybarPopupClearTimer) waybarPopupClearTimer.stop();
        if (waybar) {
            launcherFloatCloseTimer.stop();
            launcherFloatLatch = false;
            launcherFloatClosing = false;
            if (pill.surface.length > 0) {
                pill.waybarPopupAnchor = null;
                pill.waybarPopupAlign = "center";
                pill.waybarPopupName = pill.surface;
                pill.surfaceItem(pill.surface);
            }
        } else {
            pill.waybarPopupName = "";
            pill.waybarPopupAnchor = null;
            pill.waybarPopupAlign = "right";
            pill.waybarAnchorPending = false;
            if (launcherOpen && launcherPlace !== "auto") {
                launcherFloatClosing = false;
                launcherFloatLatch = true;
            }
        }
    }
    Timer {
        id: launcherFloatCloseTimer
        interval: Math.max(1, Motion.pillStandard) + 40
        onTriggered: {
            pill.launcherFloatLatch = false;
            pill.launcherFloatClosing = false;
        }
    }
    readonly property bool clipboardOpen: surface === "clipboard"
    readonly property bool fileTrayOpen: surface === "filetray"
    readonly property bool emojiOpen: surface === "emoji"
    readonly property bool scratchOpen: surface === "scratch"
    readonly property bool wallpaperOpen: surface === "wallpaper"
    readonly property bool powerOpen: surface === "power"
    readonly property bool mediaOpen: surface === "media"
    readonly property bool timerOpen: surface === "timer"
    readonly property bool utilitiesOpen: surface === "utilities"
    readonly property bool keybindsOpen: surface === "keybinds"
    readonly property bool linkOpen: surface === "link"
    readonly property bool weatherOpen: surface === "weather"
    readonly property bool wifiOpen: surface === "wifi"
    readonly property bool btOpen: surface === "bt"
    readonly property bool batteryOpen: surface === "battery"
    readonly property bool recorderOpen: surface === "recorder"
    readonly property bool sysmonOpen: surface === "sysmon"
    readonly property bool aiUsageOpen: surface === "aiUsage"
    readonly property bool appearanceOpen: surface === "appearance"
    readonly property bool appcatOpen: surface === "appcat"
    readonly property bool displayOpen: surface === "display"
    readonly property bool modulesOpen: surface === "modules"
    readonly property bool waybarModulesOpen: surface === "waybarmodules"
    readonly property bool themeOpen: surface === "theme"
    readonly property bool accentOpen: surface === "accent"
    readonly property bool glassOpen: surface === "glass"
    readonly property bool fontColorOpen: surface === "fontcolor"
    readonly property bool typographyOpen: surface === "typography"
    readonly property bool interfaceOpen: surface === "interface"
    readonly property bool rightClickOpen: surface === "rightclick"
    readonly property bool fontpickerOpen: surface === "fontpicker"
    readonly property bool lockSettingsOpen: surface === "locksettings"
    readonly property bool updateOpen: surface === "update"
    readonly property bool profileOpen: surface === "profile"
    readonly property bool surfacestylesOpen: surface === "surfacestyles"
    readonly property bool systemtoolsOpen: surface === "systemtools"
    readonly property bool wallpaperSettingsOpen: surface === "wallpapersettings"
    readonly property var settingsSurfaces: [
        "appearance", "appcat", "surfacestyles", "display", "modules", "waybarmodules", "theme",
        "accent", "glass", "fontcolor", "typography", "interface", "rightclick",
        "fontpicker", "locksettings", "update", "profile", "systemtools",
        "wallpapersettings"
    ]
    readonly property bool settingsLike: settingsSurfaces.indexOf(surface) >= 0
    function isSettingsSurface(name) {
        return !!name && settingsSurfaces.indexOf(name) >= 0;
    }
    readonly property bool hasMedia: Players.list.length > 0

    readonly property var netDevices: (typeof Networking !== "undefined" && Networking && Networking.devices) ? Networking.devices.values : []
    readonly property var wifiDev: netDevices.find(function(d) { return d && d.type === DeviceType.Wifi }) || null
    readonly property bool wifiOn: (typeof Networking !== "undefined" && Networking) ? Networking.wifiEnabled : false
    readonly property var wifiNets: (wifiDev && wifiDev.networks) ? wifiDev.networks.values : []
    readonly property var wifiActive: wifiNets.find(function(n) { return n && n.connected }) || null
    readonly property real wifiLevel: (wifiActive && wifiActive.signalStrength) || 0
    readonly property var btAdapter: (typeof Bluetooth !== "undefined" && Bluetooth) ? Bluetooth.defaultAdapter : null
    readonly property bool btOn: btAdapter ? btAdapter.enabled === true : false
    readonly property bool surfaceOpen: surface.length > 0
    property bool hoverLatch: false

    function closeWaybarDrawer() {
        hoverLatch = false;
        expandLatch = false;
        pinned = false;
    }

    property bool bootSettled: false

    Timer {
        interval: 3000
        running: true
        onTriggered: pill.bootSettled = true
    }

    readonly property bool expanded: surfaceOpen || held || hoverLatch || expandLatch

    onExpandedChanged: {
        if (pill.expanded)
            Weather.needed = true;
    }

    readonly property bool stripBar: Flags.mainDisplay === "strip"

    readonly property bool waybar: Flags.mainDisplay === "waybar"

    readonly property string waybarStyle: Waybar.style(Flags.styleWaybar)
    readonly property bool waybarRail: waybarStyle === "rail"
    readonly property bool waybarIslands: waybarStyle === "islands"
    readonly property bool waybarCapsule: waybarStyle === "capsule"
    readonly property bool waybarBare: waybarStyle === "minimal"
    readonly property real waybarDens: Waybar.density(Flags.waybarDensity)

    readonly property bool waybarCardMode: waybar && (mode === "quickChoose"
        || mode === "quickCount" || mode === "dragOver" || dragActive)
    readonly property bool waybarBarMode: waybar && !waybarCardMode && mode !== "game"

    readonly property real waybarCapsuleH: restH - 4 * s
    readonly property real waybarCapsuleTop: (restH - waybarCapsuleH) / 2
    readonly property real waybarCapsuleMinShare: 0.62

    readonly property bool waybarDrawer: waybar && mode === "hover"

    property Item waybarPopupAnchor: null
    property string waybarPopupAlign: "right"
    property bool waybarAnchorPending: false
    property string waybarPopupName: ""

    function requestWaybarSurface(name, anchor, align) {
        waybarPopupAnchor = anchor || null;
        waybarPopupAlign = align || "right";
        waybarAnchorPending = true;
        requestSurface(name);
    }

    function surfaceLoaderActive(name) {
        const ld = name && pill.loaders[name] ? pill.loaders[name]() : null;
        return !!ld && ld.active === true;
    }

    readonly property var waybarPopupSize: (waybar && waybarPopupName && surfaces[waybarPopupName]
            && surfaceLoaderActive(waybarPopupName))
        ? surfaces[waybarPopupName].size(true)
        : Qt.size(0, 0)
    readonly property real waybarPopupW: {
        const avail = Math.max(0, barWidth - 16 * s);
        return Math.max(0, Math.min(waybarPopupSize.width, avail));
    }
    readonly property real waybarScreenMargin: 8 * s
    readonly property real waybarPanelBottom: (waybarCapsule && capsulePanel.visible)
        ? capsulePanel.mapToItem(pill, 0, capsulePanel.height).y
        : restH
    readonly property real waybarPanelGap: (waybarCapsule && capsulePanel.visible) ? 6 * s : 8 * s
    readonly property real waybarPopupYBase: waybarPanelBottom + waybarPanelGap
    readonly property real waybarDrawerW: 296 * s
    readonly property real waybarDrawerH: drawerBody.implicitHeight + 28 * s
    readonly property real waybarDrawerX: {
        if (!waybar)
            return 0;
        const raw = waybarCapsule
            ? capsulePanel.mapToItem(pill, capsulePanel.width, 0).x - waybarDrawerW
            : width - waybarDrawerW - 10 * s;
        const maxX = Math.max(8 * s, width - waybarDrawerW - 8 * s);
        return Math.max(8 * s, Math.min(raw, maxX));
    }
    readonly property real waybarDrawerY: {
        if (!waybar)
            return 0;
        const maxY = Math.max(8 * s, overlayScreenH - waybarDrawerH - 8 * s);
        return Math.max(8 * s, Math.min(waybarPopupYBase, maxY));
    }
    readonly property real waybarPopupH: {
        if (!waybar || !waybarPopupName)
            return waybarPopupSize.height;
        const raw = waybarPopupSize.height;
        if (waybarPopupName === "launcher" && launcherPlace !== "auto") {
            if (launcherPlace === "center")
                return Math.min(raw, Math.max(140 * s, overlayScreenH - 16 * s));
            if (launcherPlace === "bottomLeft" || launcherPlace === "bottomCenter"
                || launcherPlace === "bottomRight")
                return Math.min(raw, Math.max(140 * s,
                    overlayScreenH - waybarBottomClear - waybarScreenMargin));
            return Math.min(raw, Math.max(140 * s,
                overlayScreenH - waybarPopupYBase - waybarScreenMargin));
        }
        return Math.min(raw, Math.max(120 * s,
            overlayScreenH - waybarPopupYBase - waybarScreenMargin));
    }
    readonly property real waybarBottomClear: ((Flags.dockEnabled && !Flags.gameMode)
        ? dockReserveScaled() + 10 * s : 16 * s)

    function launcherWaybarX(w) {
        const margin = 16 * s;
        let x = (pill.width - w) / 2;
        if (launcherPlace === "topLeft" || launcherPlace === "bottomLeft")
            x = margin;
        else if (launcherPlace === "topRight" || launcherPlace === "bottomRight")
            x = pill.width - w - margin;
        return Math.max(8 * s, Math.min(x, Math.max(8 * s, pill.width - w - 8 * s)));
    }

    function launcherWaybarY(h) {
        if (launcherPlace === "center")
            return Math.max(8 * s, (overlayScreenH - h) / 2);
        if (launcherPlace === "bottomLeft" || launcherPlace === "bottomCenter" || launcherPlace === "bottomRight")
            return Math.max(8 * s, overlayScreenH - h - waybarBottomClear);
        return Math.max(8 * s, waybarPopupYBase);
    }

    readonly property real waybarPopupY: {
        if (!waybar || !waybarPopupName)
            return waybarPopupYBase;
        if (waybarPopupName === "launcher" && launcherPlace !== "auto")
            return launcherWaybarY(waybarPopupH);
        const maxY = Math.max(8 * s, overlayScreenH - waybarPopupH - waybarScreenMargin);
        return Math.max(8 * s, Math.min(waybarPopupYBase, maxY));
    }
    readonly property real waybarPopupX: {
        if (!waybar || !waybarPopupName)
            return 0;
        const w = waybarPopupW;
        if (waybarPopupName === "launcher" && launcherPlace !== "auto")
            return launcherWaybarX(w);
        let x = pill.width - w - 10 * s;
        const a = pill.waybarPopupAnchor;
        if (a) {
            void a.x;
            void a.width;
            const p = a.mapToItem(pill, 0, 0);
            if (pill.waybarPopupAlign === "center")
                x = p.x + (a.width - w) / 2;
            else if (pill.waybarPopupAlign === "left")
                x = p.x;
            else
                x = p.x + a.width - w;
        } else if (isSettingsSurface(pill.waybarPopupName)) {
            x = pill.waybarCapsule
                ? capsulePanel.mapToItem(pill, capsulePanel.width, 0).x - w
                : pill.width - w - 10 * s;
        } else if (pill.waybarCapsule && pill.waybarPopupAlign !== "center") {
            x = capsulePanel.mapToItem(pill, capsulePanel.width, 0).x - w;
        } else if (pill.waybarPopupAlign === "center") {
            x = (pill.width - w) / 2;
        }
        const maxX = Math.max(8 * s, pill.width - w - 8 * s);
        return Math.max(8 * s, Math.min(x, maxX));
    }

    readonly property var zeroHit: ({ x: 0, y: 0, w: 0, h: 0 })
    readonly property var hitRects: {
        if (!waybar) {
            const baseW = Math.max(width, targetW);
            return [{
                x: (width - baseW) / 2,
                y: 0,
                w: baseW + inputPadRight,
                h: Math.max(height, targetH)
            }];
        }
        if (mode === "game" || mode === "quickChoose" || mode === "quickCount"
            || mode === "dragOver" || dragActive)
            return [{ x: 0, y: 0, w: width, h: height }];
        if (waybarCapsule) {
            void capsulePanel.x;
            void capsulePanel.y;
            void capsulePanel.width;
            void capsulePanel.height;
            const p = capsulePanel.mapToItem(pill, 0, 0);
            return [{ x: p.x, y: p.y, w: capsulePanel.width, h: capsulePanel.height }];
        }
        if (waybarIslands) {
            const out = [];
            const plates = [leftIsland, clockIsland, rightIsland];
            for (let i = 0; i < plates.length; i++) {
                const it = plates[i];
                void it.x;
                void it.y;
                void it.width;
                void it.height;
                const p = it.mapToItem(pill, 0, 0);
                out.push({ x: p.x, y: p.y, w: it.width, h: it.height });
            }
            return out;
        }
        if (waybarBare) {
            void barLeft.x;
            void barLeft.y;
            void barLeft.width;
            void barRight.x;
            void barRight.y;
            void barRight.width;
            const l = barLeft.mapToItem(pill, 0, 0);
            const r = barRight.mapToItem(pill, 0, 0);
            const pad = 8 * s;
            const x0 = Math.max(0, l.x - pad);
            const x1 = Math.min(width, r.x + barRight.width + pad);
            return [{ x: x0, y: 0, w: Math.max(0, x1 - x0), h: restH }];
        }
        return [{ x: 0, y: 0, w: width, h: restH }];
    }
    readonly property var hitA: hitRects.length > 0 ? hitRects[0] : zeroHit
    readonly property var hitB: hitRects.length > 1 ? hitRects[1] : zeroHit
    readonly property var hitC: hitRects.length > 2 ? hitRects[2] : zeroHit
    readonly property var hitDrawer: pill.waybarDrawer
        ? ({ x: waybarDrawerX, y: waybarDrawerY, w: waybarDrawerW, h: waybarDrawerH })
        : zeroHit

    function hitAt(lx, ly) {
        const rects = [hitA, hitB, hitC, hitDrawer];
        for (let i = 0; i < rects.length; i++) {
            const r = rects[i];
            if (r && r.w > 0 && r.h > 0
                && lx >= r.x && lx <= r.x + r.w
                && ly >= r.y && ly <= r.y + r.h)
                return true;
        }
        return false;
    }

    readonly property bool waybarGlassy: Flags.glass && !Theme.oled
    readonly property real waybarPanelAlpha: {
        if (!waybarGlassy)
            return Math.max(0, Math.min(1, Flags.pillOpacity));
        return Math.max(0.35, Math.min(0.95, 0.78 * Flags.pillOpacity));
    }
    readonly property real waybarVeil: waybarGlassy
        ? Math.min(0.3, 0.06 + 0.12 * (Flags.glassText || 0))
        : 0
    readonly property color waybarPanel: Qt.alpha(Theme.tileBg, waybarPanelAlpha)
    readonly property color waybarBorder: (Flags.glassText || 0) > 0
        ? Qt.alpha(Theme.cream, Math.min(0.28, 0.08 + 0.1 * (Flags.glassText || 0)))
        : Theme.hairSoft
    readonly property real waybarShadowOpacity: Theme.shadowOpacity
    readonly property color waybarScrimTop: Qt.alpha(Theme.oled ? "#000000" : Theme.tileBg, 0.7)
    readonly property color waybarScrimMid: Qt.alpha(Theme.oled ? "#000000" : Theme.tileBg, 0.32)
    readonly property color waybarScrimBottom: Qt.alpha(Theme.oled ? "#000000" : Theme.tileBg, 0)

    readonly property color waybarChipBg: Qt.alpha(Theme.cream, 0.08)

    readonly property bool monFocused: Wm.screenFocused(pill.screenName)

    onMonFocusedChanged: if (!monFocused && (Flags.autoHide || waybarDrawer)) {
        revealSession = false;
        hoverLatch = false;
        expandLatch = false;
    }

    readonly property bool transientLive: (toastActive && !waybar) || quickChoosing || quickCounting

    /**
     * True when the pill should retract off the top edge: auto-hide is on and
     * nothing is holding the pill open — no reveal session under the cursor, no
     * expansion (pin, latch or open surface), no in-flight file drop, no game
     * bar, and no live transient overlay. This is the single central gate for
     * auto-hide: it deliberately does not key off monitor focus, so any
     * cursor-less appearance (a workspace switch, an OSD flash, a toast, a
     * quick-record overlay) retracts by itself once it is done. The reveal
     * strip above it still catches the pointer, so a hidden pill slides back in
     * on reach. Deliberately ignores raw `hovered`: the reveal session flag
     * (with its 350ms grace) is what keeps the pill up while the cursor is near
     * it, so a cursor sitting on the strip's edge cannot bounce it.
     */
    readonly property bool hidden: Flags.autoHide && !revealSession && !expanded && !dragActive
        && !transientLive && mode !== "game" && !launcherFloatLatch

    readonly property string specialView: {
        var sw = Wm.specialWorkspaceName(pill.screenName);
        if (sw && sw.indexOf("special:") === 0) {
            var id = sw.slice("special:".length);
            var sl = Spaces.list;
            for (var j = 0; j < sl.length; j++)
                if (sl[j] && sl[j].id === id)
                    return sl[j].name;
            if (id === "minimized") return "Minimized";
            if (id === "private") return "Private";
            if (id === "stash") return "Stash";
            return id.charAt(0).toUpperCase() + id.slice(1);
        }
        return "";
    }
    readonly property bool toastActive: Notifs.popups.length > 0 && Wm.screenFocused(pill.screenName)
    readonly property bool toastShown: waybar ? toastActive : mode === "toast"
    readonly property bool osdActive: osd.flashing

    /**
     * Hard suppression reasons the recording-state OSD must still respect.
     * Surface/pin suppression is soft here: recording is normally started or
     * stopped from the Recorder surface itself, so its state OSD may override
     * an open surface or a pinned pill.
     */
    readonly property bool osdHardSuppressed: quickChoosing || quickCounting
        || mode === "game" || (toastActive && Notifs.toastCritical)

    onOsdActiveChanged: if (osdActive && toastActive && !Notifs.toastCritical) Notifs.clearPopups()

    readonly property bool quickHere: ScreenRec.quickMon === screenName
    readonly property bool quickChoosing: quickHere && ScreenRec.quickChoosing && !surfaceOpen
    readonly property bool quickCounting: quickHere && ScreenRec.counting && !recorderOpen
    property int quickIndex: 0
    property int quickScreenIndex: 0

    onQuickChoosingChanged: if (quickChoosing) {
        quickIndex = 0;
        quickScreenIndex = 0;
    }

    Connections {
        target: ScreenRec
        function onQuickScreenChoosingChanged() {
            if (ScreenRec.quickScreenChoosing)
                pill.quickScreenIndex = 0;
        }
    }

    readonly property real restW: 160 * s
    readonly property real restH: waybar
        ? Waybar.heightPx(Flags.waybarHeight) * s
        : 38 * s

    readonly property real stripPad: 20 * s
    readonly property real stripGap: 16 * s
    readonly property real stripCap: Math.max(320 * s, Math.min(600 * s, (barWindow ? barWindow.width : 1920 * s) - 60 * s))

    readonly property real stripArtW: 22 * s
    readonly property real stripMinTitle: 55 * s
    readonly property real stripMaxTitle: 220 * s

    readonly property real stripVizW: (Cava.bars * 1.8 + (Cava.bars - 1) * 1.2) * s
    readonly property real stripRecW: stripRec.contentWidth

    readonly property int stripMediaGaps: 2 + (Cava.active ? 1 : 0) + (ScreenRec.recording ? 1 : 0)

    readonly property bool stripMedia: Players.has && stripRoomForTitle >= stripMinTitle
    readonly property real stripRoomForTitle: stripCap - 2 * stripPad - stripArtW - stripFixedW
        - 4 * stripGap - stripMediaGaps * stripGap
        - (Cava.active ? stripVizW : 0) - (ScreenRec.recording ? stripRecW : 0)
    readonly property real stripTitleW: stripMedia ? Math.min(stripMaxTitle, stripRoomForTitle, Math.max(stripMinTitle, stripTitleMetrics.advanceWidth)) : 0
    readonly property real stripFixedW: stripDay.implicitWidth + stripTime.implicitWidth
        + stripWs.implicitWidth + stripLay.implicitWidth + stripBat.implicitWidth

    readonly property real stripFaceW: {
        let w = 2 * stripPad + stripFixedW + 4 * stripGap;
        if (stripMedia) {
            w += stripArtW + stripGap + stripTitleW;
            if (Cava.active) w += stripVizW + stripGap;
            if (ScreenRec.recording) w += stripRecW + stripGap;
            w += stripGap;
        } else if (ScreenRec.recording) {
            w += stripRecW + stripGap;
        }
        return w;
    }
    readonly property real hoverPad: 20 * s
    readonly property real hoverW: hoverRow.implicitWidth + 2 * hoverPad
    readonly property real hoverH: 58 * s
    readonly property real mixerH: (["comb", "slats", "stipple", "weave"].indexOf(Flags.styleMixer) >= 0 ? 222 : 214) * s
    readonly property real soundW: 460 * s
    readonly property real clipboardW: 360 * s
    readonly property real clipboardH: 332 * s
    readonly property real fileTrayW: 640 * s
    readonly property real fileTrayH: 224 * s
    readonly property real scratchW: 556 * s
    readonly property real scratchH: 348 * s
    readonly property real wallpaperW: 720 * s
    readonly property real wallpaperH: 172 * s
    readonly property real powerW: 330 * s
    readonly property real powerH: 150 * s
    readonly property bool chaldeaMedia: ["rail", "sleeve", "ledger", "matrix", "title"].indexOf(Flags.styleMedia) >= 0
    readonly property real mediaW: (pill.chaldeaMedia ? 520 : 470) * s
    readonly property real mediaH: (pill.chaldeaMedia ? 168 : 132) * s
    readonly property real batteryW: 316 * s
    readonly property real wifiW: 272 * s
    readonly property real btW: 286 * s
    readonly property real recorderW: 384 * s
    readonly property real sysmonW: 392 * s
    readonly property real aiUsageW: 392 * s
    readonly property real utilitiesW: 340 * s
    readonly property real keybindsW: 380 * s
    readonly property real settingsScale: 0.9
    readonly property real settingsW: 392 * s * settingsScale
    readonly property real profileW: 620 * s * settingsScale
    readonly property real toastW: 342 * s
    readonly property real hiddenOffset: height + (barWindow ? barWindow.topGap : 0)
    readonly property real toastX: waybar ? Math.max(8 * s, (width - toastW) / 2) : 0
    readonly property real toastCardW: waybar ? toastW : width
    readonly property real toastCardH: waybar
        ? (toastLoader.item ? toastLoader.item.implicitHeight + 24 * s : restH)
        : height
    readonly property real toastScreenY: {
        if (!waybar)
            return 0;
        if (hidden)
            return 12 * s;
        let base = waybarPopupYBase;
        const tx0 = toastX;
        const tx1 = tx0 + toastW;
        if (surfaceOpen && waybarPopupName) {
            const px0 = waybarPopupX;
            const px1 = px0 + waybarPopupW;
            if (tx0 < px1 && tx1 > px0)
                base = waybarPopupY + waybarPopupH + 8 * s;
        } else if (pill.waybarDrawer) {
            const dx0 = waybarDrawerX;
            const dx1 = dx0 + waybarDrawerW;
            if (tx0 < dx1 && tx1 > dx0)
                base = waybarDrawerY + waybarDrawerH + 8 * s;
        }
        const maxY = Math.max(8 * s, overlayScreenH - toastCardH - 8 * s);
        return Math.max(8 * s, Math.min(base, maxY));
    }
    readonly property real toastY: waybar ? toastScreenY + (hidden ? hiddenOffset : 0) : 0
    readonly property real quickChooseW: 344 * s
    readonly property real quickChooseH: 76 * s
    readonly property real quickCountW: 150 * s
    readonly property real quickCountH: 64 * s
    readonly property real dragOverW: 300 * s
    readonly property real dragOverH: 126 * s
    readonly property real gameH: waybar ? restH : 34 * s
    readonly property real gameW: barWindow ? barWindow.width : 1920
    readonly property real restCorner: 18 * s
    readonly property real openCorner: 22 * s

    readonly property real overlayScreenW: barWindow ? barWindow.width : 1920 * s
    readonly property real overlayScreenH: barWindow ? barWindow.height : 1080 * s

    function dockReserveScaled() {
        const sd = (overlayScreenH / 1080) * Flags.dockUiScale;
        return ((Flags.dockMinimal ? 58 : 68) + 4 * Flags.topGap + 12 * Flags.dockGap) * sd;
    }

    readonly property size launcherSize: {
        void ldLauncher.item;
        const it = ldLauncher.item;
        const w = it && it.preferredW > 0 ? it.preferredW : 360;
        const h = it && it.preferredH > 0 ? it.preferredH : 332;
        return Qt.size(w * s, h * s);
    }

    readonly property real launcherEdge: 16 * s
    readonly property real launcherTopY: {
        const gap = barWindow && barWindow.topGap !== undefined
            ? barWindow.topGap : 8 * Flags.topGap * s;
        const band = stripBar ? restH : gap + restH;
        return band + 10 * s;
    }
    readonly property real launcherDockClear: (Flags.dockEnabled && !Flags.gameMode)
        ? dockReserveScaled() + 10 * s : 0
    readonly property real launcherBottomClear: launcherEdge + launcherDockClear
    readonly property real launcherAvailH: {
        if (launcherPlace === "center")
            return Math.max(120 * s, overlayScreenH - 2 * launcherEdge);
        return Math.max(120 * s, overlayScreenH - launcherTopY - launcherBottomClear);
    }
    readonly property real launcherCardW: Math.min(launcherSize.width,
        Math.max(220 * s, overlayScreenW - 2 * launcherEdge))
    readonly property real launcherCardH: Math.min(launcherSize.height, launcherAvailH)
    readonly property real launcherCardX: {
        let x = (overlayScreenW - launcherCardW) / 2;
        if (launcherPlace === "topLeft" || launcherPlace === "bottomLeft")
            x = launcherEdge;
        else if (launcherPlace === "topRight" || launcherPlace === "bottomRight")
            x = overlayScreenW - launcherCardW - launcherEdge;
        return Math.max(8 * s, Math.min(x, overlayScreenW - launcherCardW - 8 * s));
    }
    readonly property real launcherCardY: {
        let y = launcherTopY;
        if (launcherPlace === "center")
            y = (overlayScreenH - launcherCardH) / 2;
        else if (launcherPlace === "bottomLeft" || launcherPlace === "bottomCenter" || launcherPlace === "bottomRight")
            y = overlayScreenH - launcherCardH - launcherBottomClear;
        return Math.max(8 * s, Math.min(y, overlayScreenH - launcherCardH - 8 * s));
    }

    function surfaceItem(name, peek) {
        if (!pill.loaders[name])
            return null;
        const ld = pill.loaders[name]();
        if (!ld)
            return null;
        if (peek)
            return ld.active ? ld.item : null;
        ld.active = true;
        pill.cancelUnload(name);
        return ld.item;
    }

    readonly property var surfaces: ({
        calendar:  { size: (peek) => { const it = surfaceItem("calendar", peek); return Qt.size((it.implicitWidth > 0 ? it.implicitWidth : 282 * s) + 36 * s, it.implicitHeight + 32 * s); }, ame: () => surfaceItem("calendar") },
        weather:   { size: (peek) => { const it = surfaceItem("weather", peek); return Qt.size((it.implicitWidth > 0 ? it.implicitWidth : 282 * s) + 36 * s, it.implicitHeight + 32 * s); }, ame: () => surfaceItem("weather") },
        launcher:  { size: (peek) => { surfaceItem("launcher", peek); return pill.launcherSize; }, ame: () => surfaceItem("launcher") },
        clipboard: { size: (peek) => { surfaceItem("clipboard", peek); return Qt.size(clipboardW, clipboardH); }, ame: () => surfaceItem("clipboard") },
        filetray:  { size: (peek) => { surfaceItem("filetray", peek); return Qt.size(fileTrayW, fileTrayH); }, ame: () => surfaceItem("filetray") },
        emoji:     { size: (peek) => { surfaceItem("emoji", peek); return Qt.size(clipboardW, clipboardH); }, ame: () => surfaceItem("emoji") },
        scratch:   { size: (peek) => { surfaceItem("scratch", peek); return Qt.size(scratchW, scratchH); }, ame: () => surfaceItem("scratch") },
        wallpaper: { size: (peek) => { surfaceItem("wallpaper", peek); return Qt.size(wallpaperW, wallpaperH); }, ame: () => null },
        power:     { size: (peek) => { surfaceItem("power", peek); return Qt.size(powerW, powerH); }, ame: () => surfaceItem("power") },
        media:     { size: (peek) => { surfaceItem("media", peek); return Qt.size(mediaW, mediaH); }, ame: () => surfaceItem("media") },
        timer:     { size: (peek) => { const it = surfaceItem("timer", peek); return Qt.size((it.implicitWidth > 0 ? it.implicitWidth : 282 * s) + 36 * s, it.implicitHeight + 32 * s); }, ame: () => surfaceItem("timer") },
        mixer:     { size: (peek) => Qt.size(93 * Math.max(4, surfaceItem("mixer", peek).faderCount) * s, mixerH), ame: () => surfaceItem("mixer") },
        sound:     { size: (peek) => Qt.size(soundW, surfaceItem("sound", peek).implicitHeight + 28 * s), ame: () => surfaceItem("sound") },
        link:      { size: (peek) => { const it = surfaceItem("link", peek); return Qt.size(it.desiredW, it.implicitHeight + 26 * s); }, ame: () => surfaceItem("link") },
        wifi:      { size: (peek) => Qt.size(wifiW, surfaceItem("wifi", peek).implicitHeight + 26 * s), ame: () => surfaceItem("wifi") },
        bt:        { size: (peek) => Qt.size(btW, surfaceItem("bt", peek).implicitHeight + 26 * s), ame: () => surfaceItem("bt") },
        battery:   { size: (peek) => Qt.size(batteryW, surfaceItem("battery", peek).implicitHeight + 26 * s), ame: () => surfaceItem("battery") },
        recorder:  { size: (peek) => Qt.size(recorderW, surfaceItem("recorder", peek).implicitHeight + 33 * s), ame: () => surfaceItem("recorder") },
        sysmon:    { size: (peek) => Qt.size(sysmonW, surfaceItem("sysmon", peek).implicitHeight + 33 * s), ame: () => surfaceItem("sysmon") },
        aiUsage:   { size: (peek) => Qt.size(aiUsageW, surfaceItem("aiUsage", peek).implicitHeight + 33 * s), ame: () => surfaceItem("aiUsage") },
        utilities: { size: (peek) => Qt.size(utilitiesW, surfaceItem("utilities", peek).implicitHeight + 28 * s), ame: () => surfaceItem("utilities") },
        keybinds:  { size: (peek) => Qt.size(keybindsW, surfaceItem("keybinds", peek).implicitHeight + 28 * s), ame: () => surfaceItem("keybinds") },
        appearance: { size: (peek) => Qt.size(settingsW, surfaceItem("appearance", peek).implicitHeight + 29 * s), ame: () => surfaceItem("appearance") },
        appcat:     { size: (peek) => Qt.size(settingsW, surfaceItem("appcat", peek).implicitHeight + 29 * s), ame: () => surfaceItem("appcat") },
        surfacestyles: { size: (peek) => Qt.size(settingsW, surfaceItem("surfacestyles", peek).implicitHeight + 29 * s), ame: () => surfaceItem("surfacestyles") },
        display:    { size: (peek) => Qt.size(settingsW, surfaceItem("display", peek).implicitHeight + 29 * s), ame: () => surfaceItem("display") },
        modules:    { size: (peek) => Qt.size(settingsW, surfaceItem("modules", peek).implicitHeight + 29 * s), ame: () => surfaceItem("modules") },
        waybarmodules: { size: (peek) => Qt.size(settingsW, surfaceItem("waybarmodules", peek).implicitHeight + 29 * s), ame: () => surfaceItem("waybarmodules") },
        theme:      { size: (peek) => Qt.size(settingsW, surfaceItem("theme", peek).implicitHeight + 29 * s), ame: () => surfaceItem("theme") },
        accent:     { size: (peek) => Qt.size(settingsW, surfaceItem("accent", peek).implicitHeight + 29 * s), ame: () => surfaceItem("accent") },
        glass:      { size: (peek) => Qt.size(settingsW, surfaceItem("glass", peek).implicitHeight + 29 * s), ame: () => surfaceItem("glass") },
        fontcolor:  { size: (peek) => Qt.size(settingsW, surfaceItem("fontcolor", peek).implicitHeight + 29 * s), ame: () => surfaceItem("fontcolor") },
        typography: { size: (peek) => Qt.size(settingsW, surfaceItem("typography", peek).implicitHeight + 29 * s), ame: () => surfaceItem("typography") },
        interface:  { size: (peek) => Qt.size(settingsW, surfaceItem("interface", peek).implicitHeight + 29 * s), ame: () => surfaceItem("interface") },
        rightclick: { size: (peek) => Qt.size(settingsW, surfaceItem("rightclick", peek).implicitHeight + 29 * s), ame: () => surfaceItem("rightclick") },
        fontpicker: { size: (peek) => Qt.size(settingsW, surfaceItem("fontpicker", peek).implicitHeight + 29 * s), ame: () => surfaceItem("fontpicker") },
        wallpapersettings: { size: (peek) => Qt.size(settingsW, surfaceItem("wallpapersettings", peek).implicitHeight + 29 * s), ame: () => surfaceItem("wallpapersettings") },
        update:     { size: (peek) => Qt.size(settingsW, surfaceItem("update", peek).implicitHeight + 29 * s), ame: () => surfaceItem("update") },
        profile:   { size: (peek) => Qt.size(profileW, surfaceItem("profile", peek).implicitHeight + 29 * s), ame: () => surfaceItem("profile") },
        locksettings: { size: (peek) => Qt.size(settingsW, surfaceItem("locksettings", peek).implicitHeight + 29 * s), ame: () => surfaceItem("locksettings") },
        systemtools: { size: (peek) => Qt.size(settingsW, surfaceItem("systemtools", peek).implicitHeight + 29 * s), ame: () => surfaceItem("systemtools") }
    })

    readonly property var loaders: ({
        calendar:   () => ldCalendar,
        weather:    () => ldWeather,
        launcher:   () => ldLauncher,
        clipboard:  () => ldClip,
        filetray:   () => ldFileTray,
        emoji:      () => ldEmoji,
        scratch:    () => ldScratch,
        wallpaper:  () => ldWall,
        power:      () => ldPower,
        media:      () => ldMedia,
        timer:      () => ldTimer,
        mixer:      () => ldMixer,
        sound:      () => ldSound,
        link:       () => ldLink,
        wifi:       () => ldWifi,
        bt:         () => ldBt,
        battery:    () => ldBattery,
        recorder:   () => ldRecorder,
        sysmon:     () => ldSysmon,
        aiUsage:    () => ldAiUsage,
        utilities:  () => ldUtilities,
        keybinds:   () => ldKeybinds,
        appearance: () => ldAppearance,
        appcat:     () => ldAppcat,
        display:    () => ldDisplay,
        modules:    () => ldModules,
        waybarmodules: () => ldWaybarModules,
        theme:      () => ldTheme,
        accent:     () => ldAccent,
        glass:      () => ldGlass,
        fontcolor:  () => ldTypography,
        typography: () => ldTypography,
        interface:  () => ldInterface,
        rightclick: () => ldRightClick,
        fontpicker: () => ldTypography,
        wallpapersettings: () => ldWallpaperSettings,
        update:     () => ldUpdate,
        profile:   () => ldProfile,
        locksettings: () => ldLock,
        systemtools: () => ldSystemTools,
        surfacestyles: () => ldStyles
    })

    function scheduleUnload(name) {
        if (!name || !pill.loaders[name])
            return;
        const ld = pill.loaders[name]();
        if (!ld || !ld.active)
            return;
        pill.closedAt[name] = Date.now();
        sweepTimer.start();
    }

    function cancelUnload(name) {
        if (!name)
            return;
        delete pill.closedAt[name];
        if (Object.keys(pill.closedAt).length === 0)
            sweepTimer.stop();
    }

    function idleFor(name) {
        var v = pill.unloadIdleMs[name];
        if (v === undefined)
            v = pill.unloadIdleMs.default;
        return v;
    }

    function dropClosed(name) {
        const fn = pill.loaders[name];
        const ld = fn ? fn() : null;
        const wasLive = !!(ld && ld.active);
        if (wasLive)
            ld.active = false;
        delete pill.closedAt[name];
        return wasLive;
    }

    Timer {
        id: sweepTimer
        interval: 5000
        repeat: true
        running: false
        onTriggered: {
            var now = Date.now();
            var names = Object.keys(pill.closedAt);
            names.sort(function (a, b) { return pill.closedAt[a] - pill.closedAt[b]; });
            var keeps = false;
            var dropped = false;
            for (var i = 0; i < names.length; i++) {
                const name = names[i];
                if (i >= pill.unloadKeepMax || now - pill.closedAt[name] >= pill.idleFor(name)) {
                    if (pill.dropClosed(name))
                        dropped = true;
                } else {
                    keeps = true;
                }
            }
            if (dropped)
                Qt.callLater(pill.reapJs);
            if (!keeps)
                sweepTimer.stop();
        }
    }

    function reapJs() {
        if (typeof gc === "function")
            gc();
    }

    function unloadClosedSurfaces() {
        var names = Object.keys(pill.closedAt);
        var dropped = false;
        for (var i = 0; i < names.length; i++) {
            if (pill.dropClosed(names[i]))
                dropped = true;
        }
        sweepTimer.stop();
        if (dropped)
            Qt.callLater(pill.reapJs);
    }

    readonly property string mode: (pill.launcherFloating && launcherOpen ? "rest"
        : (surfaceOpen && surfaces[surface] !== undefined ? surface
        : (dragActive ? "dragOver"
        : (Flags.gameMode ? "game"
        : (quickChoosing ? "quickChoose"
        : (quickCounting ? "quickCount"
        : (toastActive && Notifs.toastCritical && !held && !waybar ? "toast"
        : (toastActive && !held && !waybar ? "toast"
        : (expanded ? "hover" : "rest")))))))))

    property bool dragActive: false
    property string dragName: ""
    property string dragStage: ""
    property bool dragKeep: false

    signal requestSurface(string name)
    signal requestClose()

    function surfaceCall(name, method, arg) {
        if (pill.surface !== name || !pill.loaders[name])
            return false;
        const ld = pill.loaders[name]();
        if (!ld || !ld.item)
            return false;
        return ld.item[method](arg);
    }

    function mixerStep(deltaPct) {
        return pill.surfaceCall("mixer", "stepFocused", deltaPct);
    }

    function mixerFocusMove(dir) {
        pill.surfaceCall("mixer", "moveFocus", dir);
    }

    function recorderStep(deltaPct) {
        return pill.surfaceCall("recorder", "stepFocused", deltaPct);
    }

    function rowNavSurface() {
        if (!pill.isSettingsSurface(pill.surface))
            return null;
        const getLoader = pill.loaders[pill.surface];
        if (!getLoader)
            return null;
        const ld = getLoader();
        return ld ? ld.item : null;
    }

    function settingsMove(dir) {
        var nav = pill.rowNavSurface();
        if (!nav)
            return false;
        nav.kbMove(dir);
        return true;
    }

    function settingsAdjust(dir) {
        var nav = pill.rowNavSurface();
        if (!nav)
            return false;
        nav.kbAdjust(dir);
        return true;
    }

    function settingsActivate() {
        var nav = pill.rowNavSurface();
        if (!nav)
            return false;
        nav.kbActivate();
        return true;
    }

    function quickMove(dir) {
        if (ScreenRec.quickScreenChoosing) {
            const n = ScreenRec.monitors.length;
            if (n > 0)
                pill.quickScreenIndex = ((pill.quickScreenIndex + dir) % n + n) % n;
            return;
        }
        pill.quickIndex = (pill.quickIndex + dir + 2) % 2;
    }

    function quickActivate() {
        if (ScreenRec.quickScreenChoosing) {
            const mons = ScreenRec.monitors;
            if (mons.length > 0) {
                const idx = Math.max(0, Math.min(pill.quickScreenIndex, mons.length - 1));
                pill.quickPickMonitor(mons[idx].name);
            }
            return;
        }
        pill.quickChooseSource(pill.quickIndex === 0 ? "screen" : "window");
    }

    function quickBack() {
        if (ScreenRec.quickScreenChoosing) {
            ScreenRec.quickScreenChoosing = false;
            return;
        }
        ScreenRec.quickChoosing = false;
        ScreenRec.quickScreenChoosing = false;
    }

    function quickChooseSource(kind) {
        if (kind === "screen") {
            if (ScreenRec.monitors.length > 1) {
                ScreenRec.quickScreenChoosing = true;
                return;
            }
            ScreenRec.prepareScreen(pill.screenName);
        } else if (kind === "window") {
            ScreenRec.prepareWindow();
        }
        ScreenRec.quickChoosing = false;
        ScreenRec.quickScreenChoosing = false;
    }

    function quickPickMonitor(name) {
        ScreenRec.quickChoosing = false;
        ScreenRec.quickScreenChoosing = false;
        ScreenRec.prepareScreen(name);
    }

    function surfaceBack() {
        if (pill.surface === "keybinds") {
            pill.requestSurface("interface");
            return;
        }
        const nav = pill.rowNavSurface();
        if (nav && nav.backSurface && nav.backSurface.length > 0) {
            pill.requestSurface(nav.backSurface);
            return;
        }
        pill.requestClose();
    }

    function wallpaperMove(dir) {
        pill.surfaceCall("wallpaper", "move", dir);
    }

    function fileTrayMove(dir) {
        pill.surfaceCall("filetray", "move", dir);
    }

    function fileTrayActivate() {
        pill.surfaceCall("filetray", "activate");
    }

    function wallpaperActivate() {
        pill.surfaceCall("wallpaper", "activate");
    }

    readonly property bool wallpaperSearching: pill.wallpaperOpen && ldWall.item !== null && ldWall.item.searching

    readonly property bool wallpaperWh: pill.wallpaperOpen && ldWall.item !== null && ldWall.item.whSource

    readonly property bool wallpaperWhTyping: pill.wallpaperOpen && ldWall.item !== null && ldWall.item.whTyping

    function wallpaperWhType(ch) {
        pill.surfaceCall("wallpaper", "whTypeChar", ch);
    }

    function wallpaperWhBackspace() {
        pill.surfaceCall("wallpaper", "whBackspace");
    }

    function wallpaperType(ch) {
        pill.surfaceCall("wallpaper", "startSearch", ch);
    }

    readonly property bool wallpaperMenuOpen: pill.wallpaperOpen && ldWall.item !== null && ldWall.item.menuOpen

    function wallpaperMenuMove(dir) {
        if (pill.wallpaperMenuOpen)
            ldWall.item.menuMove(dir);
    }

    function wallpaperMenuPick() {
        if (pill.wallpaperMenuOpen)
            ldWall.item.menuPick();
    }

    function wallpaperMenuClose() {
        if (pill.wallpaperMenuOpen)
            ldWall.item.menuClose();
    }

    function powerMove(dir) {
        pill.surfaceCall("power", "move", dir);
    }

    function powerPress() {
        return pill.surfaceCall("power", "pressFocused");
    }

    function powerRelease() {
        pill.surfaceCall("power", "releaseFocused");
    }

    onSurfaceOpenChanged: if (surfaceOpen) {
        pinned = false;
        revealSession = false;
        hoverLatch = false;
        expandLatch = false;
        revealTimer.stop();
        if (quickHere && ScreenRec.quickChoosing) {
            ScreenRec.quickChoosing = false;
            ScreenRec.quickScreenChoosing = false;
        }
    }

    QtObject {
        id: clock
        readonly property var loc: Qt.locale("en_US")
        readonly property var now: sysClock.date
        readonly property string timeFormat: (Flags.time12h ? "h:mm" : "HH:mm")
            + (Flags.clockSeconds ? ":ss" : "")
            + (Flags.time12h ? " AP" : "")
        readonly property string hhmm: Qt.formatTime(now, timeFormat)
        readonly property string date: loc.toString(now, "ddd d MMM")
        readonly property string weekday: loc.toString(now, "ddd")
    }

    SystemClock {
        id: sysClock
        precision: Flags.clockSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    Process {
        id: sleepWatcher
        running: true
        command: ["dbus-monitor", "--system",
            "type='signal',sender='org.freedesktop.login1',member='PrepareForSleep'"]
        stdout: SplitParser {
            onRead: (line) => {
                if (line.indexOf("boolean false") >= 0) {
                    sysClock.enabled = false;
                    sysClock.enabled = true;
                }
            }
        }
        onExited: () => sleepWatcher.running = true
    }

    property real morphRadius: (mode === "rest" || mode === "hover" || mode === "game") ? restCorner : openCorner

    readonly property var modeSize: ({
        toast: () => Qt.size(toastW, toastLoader.item ? toastLoader.item.implicitHeight + 24 * s : restH),
        hover: () => pill.waybar
            ? Qt.size(pill.barWidth, restH)
            : Qt.size(hoverW, hoverH),
        quickChoose: () => Qt.size(quickChooseW, quickChooseH),
        quickCount:  () => Qt.size(quickCountW, quickCountH),
        dragOver:    () => Qt.size(dragOverW, dragOverH),
        game:        () => Qt.size(gameW, gameH)
    })

    readonly property real barWidth: Math.max(restW, barWindow ? barWindow.width : 0)
    readonly property size restSize: waybar
        ? Qt.size(barWidth, restH)
        : (stripBar
            ? Qt.size(Math.max(restW, stripFaceW), restH)
            : Qt.size(Math.max(restW, restRow.implicitWidth + 36 * s), restH))

    readonly property size targetSize: {
        if (pill.waybar && (pill.surfaceOpen && surfaces[mode] || pill.mode === "toast"))
            return restSize;
        const sf = surfaces[mode];
        if (sf)
            return sf.size();
        const f = modeSize[mode];
        if (f)
            return f();
        return restSize;
    }
    readonly property real targetW: targetSize.width
    readonly property real targetH: targetSize.height

    width: targetW
    height: targetH

    readonly property real morphCloseness: {
        const d = Math.max(Math.abs(width - targetW), Math.abs(height - targetH));
        return 1 - Math.min(1, d / (110 * s));
    }

    property bool hoverSoulGate: false
    readonly property bool hoverArrived: mode === "hover" && morphCloseness > 0.55
    onHoverArrivedChanged: if (hoverArrived) hoverSoulGate = true

    property string lastMode: "rest"
    property bool hoverHop: false

    onModeChanged: {
        hoverHop = (mode === "hover" || mode === "rest") && (lastMode === "hover" || lastMode === "rest");
        lastMode = mode;
        if (mode !== "hover") {
            hoverSoulGate = false;
            soulTarget = "";
            soulWsIndex = -1;
        }
    }
    property string soulTarget: ""
    property int soulWsIndex: -1

    Behavior on width { NumberAnimation { id: morphAnimW; duration: pill.hoverHop ? Motion.pillGlide : Motion.pillMorph; easing.type: Motion.pillEase; easing.bezierCurve: Motion.morphCurve } }
    Behavior on height { NumberAnimation { id: morphAnimH; duration: pill.hoverHop ? Motion.pillGlide : Motion.pillMorph; easing.type: Motion.pillEase; easing.bezierCurve: Motion.morphCurve } }
    Behavior on morphRadius { NumberAnimation { id: morphAnimR; duration: pill.hoverHop ? Motion.pillGlide : Motion.pillMorph; easing.type: Motion.pillEase; easing.bezierCurve: Motion.morphCurve } }

    readonly property bool morphing: morphAnimW.running || morphAnimH.running || morphAnimR.running

    LiquidGlass {
        id: bud
        readonly property bool shown: pill.mode === "hover" && pill.hasMedia && !pill.waybar
        property real budR: (budArea.containsMouse ? 15 : 12) * pill.s
        width: budR * 2
        height: budR * 2
        radius: budR
        x: pill.width - budR
        anchors.verticalCenter: parent.verticalCenter
        visible: opacity > 0.01
        opacity: shown ? 1 : 0
        style: "regular"
        legacyOpacity: Flags.pillOpacity
        accent: 0.05
        sheenScale: (budArea.containsMouse ? 1.3 : 1)
        hovered: budArea.containsMouse
        Behavior on budR { NumberAnimation { duration: Motion.pillFast; easing.type: Motion.easeStandard } }
        Behavior on opacity { NumberAnimation { duration: Motion.pillStandard } }

        Canvas {
            id: budBead
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 3 * pill.s
            width: 18 * pill.s
            height: 18 * pill.s
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const c = width / 2;
                const R = (budArea.containsMouse ? 5.2 : 4) * pill.s;
                const hg = ctx.createRadialGradient(c - R * 0.32, c - R * 0.38, 0, c, c, R);
                hg.addColorStop(0, Theme.flameInk);
                hg.addColorStop(0.55, Theme.vermLit);
                hg.addColorStop(0.92, Theme.verm);
                hg.addColorStop(1, Theme.flameEmber);
                ctx.beginPath();
                ctx.arc(c, c, R, 0, 7);
                ctx.fillStyle = hg;
                ctx.fill();
                ctx.beginPath();
                ctx.ellipse(c - R * 0.62, c - R * 0.66, R * 0.6, R * 0.36);
                ctx.fillStyle = "rgba(255,246,240,0.6)";
                ctx.fill();
            }
        }

        MouseArea {
            id: budArea
            anchors.fill: parent
            enabled: bud.shown
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pill.requestSurface("media")
            onContainsMouseChanged: budBead.requestPaint()
        }
    }

    WaybarPanel {
        id: waybarBg
        visible: pill.waybarBarMode && pill.waybarStyle === "flat"
        anchors.fill: parent
        radius: 0
        hairline: false
        shadowed: false
        color: pill.waybarPanel
        veilAlpha: pill.waybarVeil
    }

    WaybarPanel {
        id: waybarGameBg
        visible: pill.waybar && pill.mode === "game"
        anchors.fill: parent
        radius: 0
        hairline: true
        shadowed: true
        shadowBlur: 0.7
        shadowVertical: 3 * pill.s
        shadowOpacity: pill.waybarShadowOpacity
        color: pill.waybarPanel
        edgeColor: pill.waybarBorder
        veilAlpha: pill.waybarVeil
    }

    WaybarPanel {
        id: waybarCardBg
        visible: pill.waybarCardMode
        anchors.fill: parent
        radius: 18 * pill.s
        hairline: true
        shadowed: true
        shadowBlur: 0.85
        shadowVertical: 8 * pill.s
        shadowOpacity: pill.waybarShadowOpacity
        color: pill.waybarPanel
        edgeColor: pill.waybarBorder
        veilAlpha: pill.waybarVeil
    }

    LiquidGlass {
        id: body
        anchors.fill: parent

        readonly property bool waybarFlat: pill.waybar
        opacity: waybarFlat ? 0 : 1
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.pillFast } }

        property real gameFlat: pill.mode === "game" ? 1 : 0
        Behavior on gameFlat { NumberAnimation { duration: Motion.pillMorph; easing.type: Motion.pillEase; easing.bezierCurve: Motion.morphCurve } }
        property real topFlat: (pill.mode === "game" || pill.stripBar || pill.waybar) ? 1 : 0
        Behavior on topFlat { NumberAnimation { duration: Motion.pillMorph; easing.type: Motion.pillEase; easing.bezierCurve: Motion.morphCurve } }

        radius: pill.morphRadius
        topLeftRadius: pill.morphRadius * (1 - topFlat)
        topRightRadius: pill.morphRadius * (1 - topFlat)
        bottomLeftRadius: pill.morphRadius * (1 - gameFlat)
        bottomRightRadius: pill.morphRadius * (1 - gameFlat)

        style: "regular"
        legacyOpacity: Flags.pillOpacity
        accent: 0.05
        veil: 0.06
        sheenScale: pill.mode === "hover" ? 1.35 : 1
        hovered: pill.mode === "hover"
        pressed: pill.dragActive
        active: pill.surfaceOpen && !pill.launcherFloating

        layer.enabled: !pill.morphing && !pill.hidden && !body.waybarFlat
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, Theme.shadowOpacity)
            shadowBlur: 0.7
            shadowVerticalOffset: 3 * pill.s
        }
    }

    readonly property point wakePoint: {
        void pill.width;
        void pill.height;
        return restClock.mapToItem(pill, restClock.width / 2, restClock.height / 2);
    }

    readonly property point soulPoint: {
        void pill.width;
        void pill.height;
        const drop = 12 * pill.s;
        if (soulTarget === "wifi")
            return wifiIcon.mapToItem(pill, wifiIcon.width / 2, wifiIcon.height + drop * 0.55);
        if (soulTarget === "bt")
            return btIcon.mapToItem(pill, btIcon.width / 2, btIcon.height + drop * 0.55);
        if (soulTarget === "battery")
            return batteryIcon.mapToItem(pill, batteryIcon.width / 2, batteryIcon.height + drop * 0.55);
        if (soulTarget === "inbox")
            return inboxIcon.mapToItem(pill, inboxIcon.width / 2, inboxIcon.height + drop * 0.55);
        if (soulTarget === "mixer")
            return mixerIcon.mapToItem(pill, mixerIcon.width / 2, mixerIcon.height + drop * 0.55);
        if (soulTarget === "power")
            return powerIcon.mapToItem(pill, powerIcon.width / 2, powerIcon.height + drop * 0.55);
        if (soulTarget === "recorder")
            return recorderIcon.mapToItem(pill, recorderIcon.width / 2, recorderIcon.height + drop * 0.55);
        if (soulTarget === "sysmon")
            return sysmonIcon.mapToItem(pill, sysmonIcon.width / 2, sysmonIcon.height + drop * 0.55);
        if (soulTarget === "wallpaper")
            return wallpaperIcon.mapToItem(pill, wallpaperIcon.width / 2, wallpaperIcon.height + drop * 0.55);
        if (soulTarget === "clipboard")
            return clipboardIcon.mapToItem(pill, clipboardIcon.width / 2, clipboardIcon.height + drop * 0.55);
        if (soulTarget === "emoji")
            return emojiIcon.mapToItem(pill, emojiIcon.width / 2, emojiIcon.height + drop * 0.55);
        if (soulTarget === "scratch")
            return scratchIcon.mapToItem(pill, scratchIcon.width / 2, scratchIcon.height + drop * 0.55);
        if (soulTarget === "launcher")
            return launcherIcon.mapToItem(pill, launcherIcon.width / 2, launcherIcon.height + drop * 0.55);
        if (soulTarget === "appearance")
            return appearanceIcon.mapToItem(pill, appearanceIcon.width / 2, appearanceIcon.height + drop * 0.55);
        if (soulTarget === "profile")
            return profileIcon.mapToItem(pill, profileIcon.width / 2, profileIcon.height + drop * 0.55);
        if (soulTarget === "ws" && soulWsIndex >= 0) {
            void ws.activeName;
            void ws.width;
            const p = ws.mapToItem(pill, ws.slotCenterX(soulWsIndex), ws.height / 2);
            return Qt.point(p.x, p.y + drop);
        }
        return ws.mapToItem(pill, ws.activeDotPoint.x, ws.activeDotPoint.y + drop);
    }

    readonly property var ameSurface: (surfaceOpen && surfaces[surface] !== undefined)
        ? surfaces[surface].ame() : null

    Ame {
        id: ame
        anchors.fill: parent
        visible: !pill.waybar
        s: pill.s
        heat: (pill.powerOpen && ldPower.item) ? ldPower.item.holdProgress : 0
        wake: pill.wakePoint
        wickDir: pill.powerOpen ? 1 : -1
        form: pill.ameSurface
            ? (pill.launcherFloating ? "off" : pill.ameSurface.ameForm)
            : (pill.mode === "hover" && pill.hoverSoulGate ? "soul" : "off")
        point: pill.ameSurface
            ? (function() {
                void surfaceHost.x;
                void surfaceHost.y;
                void pill.ameSurface.width;
                void pill.ameSurface.height;
                void pill.ameSurface.amePoint;
                const p = pill.ameSurface.mapToItem(pill, pill.ameSurface.amePoint.x, pill.ameSurface.amePoint.y);
                return Qt.point(p.x, p.y);
            })()
            : (pill.mode === "hover" ? pill.soulPoint : pill.wakePoint)
    }

    readonly property real inputPadRight: bud.shown ? bud.budR + 2 * s : 0

    onHoveredChanged: {
        if (hovered && pill.mode !== "game") {
            if (Flags.autoHide && !revealSession && !expanded && !surfaceOpen
                && !quickChoosing && !quickCounting) {
                revealSession = true;
                revealTimer.stop();
            } else if (bootSettled && !revealSession && !toastActive && !pill.waybar) {
                hoverLatch = true;
                graceTimer.stop();
            }
        } else {
            if (!pinned && !surfaceOpen && !revealSession)
                hoverLatch = false;
            graceTimer.restart();
            revealTimer.start();
        }
    }

    Timer {
        id: graceTimer
        interval: 300
        onTriggered: {
            if (pill.morphCloseness < 0.95) {
                graceTimer.restart();
                return;
            }
            pill.hoverLatch = false;
        }
    }

    Timer {
        id: revealTimer
        interval: 350
        onTriggered: {
            if (!pill.hovered && !pill.pinned && !pill.surfaceOpen)
                pill.revealSession = false;
        }
    }

    TapHandler {
        enabled: !pill.surfaceOpen && pill.mode !== "game"
        gesturePolicy: TapHandler.WithinBounds
        onTapped: {
            if (pill.waybar) {
                if (pill.expandLatch || pill.hoverLatch) {
                    pill.closeWaybarDrawer();
                    return;
                }
                pill.hoverLatch = true;
                pill.expandLatch = true;
                return;
            }
            if (pill.expandLatch) {
                pill.expandLatch = false;
                pill.hoverLatch = false;
                return;
            }
            if (Flags.expandTo === "media" && pill.hasMedia) {
                pill.requestSurface("media");
            } else if (Flags.autoHide) {
                pill.hoverLatch = !pill.hoverLatch;
            } else {
                pill.pinned = !pill.pinned;
            }
        }
    }

    readonly property var cycleSurfaces: Cycle.surfaces([Flags.cycleSlot4, Flags.cycleSlot5])

    function cycleNext() {
        return Cycle.next(pill.cycleSurfaces, pill.surface);
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        enabled: (!pill.surfaceOpen || pill.cycleSurfaces.indexOf(pill.surface) >= 0) && pill.mode !== "game"
        gesturePolicy: TapHandler.WithinBounds
        onTapped: {
            const next = pill.cycleNext();
            if (next.length === 0)
                pill.requestClose();
            else if (pill.waybar)
                pill.requestWaybarSurface(next, null, "center");
            else
                pill.requestSurface(next);
        }
    }

    property var installQueue: []

    function localPath(url) {
        var s = String(url);
        if (s.indexOf("file://") === 0)
            s = s.substring(7);
        return decodeURIComponent(s);
    }

    readonly property var installExt: /\.(appimage|deb|rpm|flatpakref|zip|tgz|txz|tbz2|ttf|otf)$|\.(pkg\.)?tar\.(gz|xz|bz2|zst)$/i

    function droppablePaths(urls) {
        var out = [];
        for (var i = 0; i < urls.length; i++)
            if (pill.installExt.test(String(urls[i])))
                out.push(pill.localPath(urls[i]));
        return out;
    }

    function trayPaths(urls) {
        var out = [];
        for (var i = 0; i < urls.length; i++) {
            var u = String(urls[i]);
            if (FileTray.isRemote(u)) {
                out.push(u);
                continue;
            }
            if (pill.installExt.test(u) || u.charAt(u.length - 1) === "/"
                || (u.indexOf("file://") !== 0 && u.charAt(0) !== "/"))
                continue;
            out.push(pill.localPath(u));
        }
        return out;
    }

    function dropLabel(urls) {
        var p = pill.localPath(urls.length ? urls[0] : "");
        return p.substring(p.lastIndexOf("/") + 1).replace(pill.installExt, "");
    }

    property bool installedAny: false
    property bool installedApp: false
    property bool installFailed: false
    property string installKind: "app"
    property string installAction: "new"
    property string installLine: ""
    property string installProto: ""
    property string installPct: ""
    property int installSeconds: 0

    function runNextInstall() {
        if (pill.installQueue.length === 0) {
            pill.dragStage = pill.installedAny ? "done" : "fail";
            (pill.installedAny ? dropDoneTimer : dropBadTimer).restart();
            return;
        }
        var next = pill.installQueue.shift();
        pill.dragName = next.substring(next.lastIndexOf("/") + 1).replace(pill.installExt, "");
        pill.installLine = "";
        pill.installProto = "";
        pill.installPct = "";
        installProc.command = ["bash", Config.hyprPath("scripts", "app-install.sh"), "install", next];
        installProc.running = true;
    }

    Process {
        id: installProc
        stdout: SplitParser {
            onRead: (data) => {
                var seg = data.split("\r").pop().replace(/\x1b\[[0-9;]*[a-zA-Z]/g, "").trim();
                if (seg.length === 0)
                    return;
                if (/^(app|native|font|wallpaper)\t/.test(seg)) {
                    pill.installProto = seg;
                } else {
                    pill.installLine = seg;
                    var pct = seg.match(/(\d{1,3})\s*%/);
                    if (pct && Number(pct[1]) <= 100)
                        pill.installPct = pct[1] + "%";
                }
            }
        }
        onExited: (exitCode) => {
            if (exitCode === 0 && pill.installProto.length > 0) {
                pill.installedAny = true;
                var parts = pill.installProto.split("\t");
                pill.installKind = parts[0];
                pill.installAction = parts[2];
                if (parts[0] === "app" || parts[0] === "native")
                    pill.installedApp = true;
                if (parts[0] === "font" && parts.length >= 4)
                    droppedFont.source = "file://" + parts[3];
            } else {
                pill.installFailed = true;
            }
            pill.runNextInstall();
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: pill.dragStage === "installing"
        onTriggered: pill.installSeconds++
    }

    FontLoader {
        id: droppedFont
        onStatusChanged: if (status === FontLoader.Ready) Theme.refreshFonts()
    }

    Timer {
        id: dropDoneTimer
        interval: 1100
        onTriggered: {
            pill.dragActive = false;
            pill.dragStage = "";
            if (pill.installedApp)
                pill.requestSurface("launcher");
        }
    }

    Timer {
        id: dropBadTimer
        interval: 1300
        onTriggered: {
            pill.dragActive = false;
            pill.dragStage = "";
        }
    }

    function dropEntered(urls, autoOpen) {
        if (pill.trayPaths(urls).length > 0) {
            pill.dragActive = true;
            pill.dragStage = "hover";
            pill.dragKeep = true;
            pill.dragName = urls.length === 1 ? FileTray.nameOf(FileTray.pathOf(String(urls[0]))) : urls.length + " files";
            if (autoOpen && !pill.surfaceOpen && pill.surface !== "filetray")
                pill.requestSurface("filetray");
            return;
        }
        pill.dragActive = true;
        pill.dragKeep = false;
        pill.dragStage = pill.droppablePaths(urls).length > 0 ? "hover" : "bad";
        pill.dragName = pill.dropLabel(urls);
    }

    function dropExited() {
        if (pill.dragStage === "hover" || pill.dragStage === "bad") {
            pill.dragActive = false;
            pill.dragStage = "";
        }
    }

    function dropDropped(urls) {
        var tray = pill.trayPaths(urls);
        if (tray.length > 0) {
            FileTray.addDropped(tray);
            pill.dragActive = false;
            pill.dragStage = "";
            pill.dragKeep = false;
            if (pill.surface !== "filetray")
                pill.requestSurface("filetray");
            return;
        }
        var files = pill.droppablePaths(urls);
        if (files.length === 0) {
            pill.dragActive = true;
            pill.dragStage = "bad";
            pill.dragName = pill.dropLabel(urls);
            dropBadTimer.restart();
            return;
        }
        pill.dragActive = true;
        pill.dragStage = "installing";
        pill.installedAny = false;
        pill.installedApp = false;
        pill.installFailed = false;
        pill.installKind = "app";
        pill.installAction = "new";
        pill.installSeconds = 0;
        pill.installQueue = files;
        pill.runNextInstall();
    }

    DropArea {
        anchors.fill: parent
        enabled: pill.dragStage !== "installing" && pill.dragStage !== "done"
        keys: ["text/uri-list"]
        onEntered: (drag) => {
            drag.acceptProposedAction();
            pill.dropEntered(drag.urls, true);
        }
        onExited: pill.dropExited()
        onDropped: (drop) => {
            drop.acceptProposedAction();
            pill.dropDropped(drop.urls);
        }
    }

    Item {
        id: dragOverView
        anchors.fill: parent
        anchors.margins: 11 * pill.s
        enabled: pill.mode === "dragOver"
        opacity: pill.mode === "dragOver" ? Math.pow(pill.morphCloseness, 1.2) : 0
        visible: opacity > 0.01

        Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard } }

        readonly property color accent: (pill.dragStage === "bad" || pill.dragStage === "fail") ? "#e0533f" : Theme.vermLit
        readonly property real brLen: 15 * pill.s
        readonly property real brThick: 2 * pill.s

        Repeater {
            model: [[0, 0], [1, 0], [0, 1], [1, 1]]
            delegate: Item {
                id: corner
                required property var modelData
                readonly property bool rightSide: modelData[0] === 1
                readonly property bool bottomSide: modelData[1] === 1
                x: rightSide ? dragOverView.width - dragOverView.brLen : 0
                y: bottomSide ? dragOverView.height - dragOverView.brLen : 0
                width: dragOverView.brLen
                height: dragOverView.brLen

                Rectangle {
                    width: dragOverView.brLen
                    height: dragOverView.brThick
                    radius: dragOverView.brThick / 2
                    color: dragOverView.accent
                    anchors.top: corner.bottomSide ? undefined : parent.top
                    anchors.bottom: corner.bottomSide ? parent.bottom : undefined
                    anchors.left: corner.rightSide ? undefined : parent.left
                    anchors.right: corner.rightSide ? parent.right : undefined
                }
                Rectangle {
                    width: dragOverView.brThick
                    height: dragOverView.brLen
                    radius: dragOverView.brThick / 2
                    color: dragOverView.accent
                    anchors.top: corner.bottomSide ? undefined : parent.top
                    anchors.bottom: corner.bottomSide ? parent.bottom : undefined
                    anchors.left: corner.rightSide ? undefined : parent.left
                    anchors.right: corner.rightSide ? parent.right : undefined
                }
            }
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - 44 * pill.s
            spacing: 7 * pill.s

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 26 * pill.s
                height: 26 * pill.s

                GlyphIcon {
                    id: dragGlyph
                    anchors.fill: parent
                    stroke: 2
                    color: dragOverView.accent
                    name: (pill.dragStage === "bad" || pill.dragStage === "fail") ? "close"
                        : (pill.dragStage === "installing" ? "reboot"
                        : (pill.dragStage === "done" ? "check"
                        : (pill.dragKeep ? "folder" : "download")))

                    RotationAnimation on rotation {
                        running: pill.dragStage === "installing"
                        loops: Animation.Infinite
                        from: 0
                        to: 360
                        duration: 900
                    }
                    onNameChanged: if (pill.dragStage !== "installing") rotation = 0
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: pill.dragStage === "bad" ? "Can't install this"
                    : (pill.dragStage === "fail" ? "Install failed"
                    : (pill.dragStage === "installing" ? ("Installing"
                        + (pill.installPct.length > 0 ? " " + pill.installPct : "")
                        + (pill.installSeconds >= 3 ? "  " + Math.floor(pill.installSeconds / 60) + ":" + String(pill.installSeconds % 60).padStart(2, "0") : ""))
                    : (pill.dragStage === "done" ? (pill.installFailed ? "Installed, some failed"
                        : (!pill.installedApp && pill.installKind === "wallpaper" ? "Wallpaper set"
                        : (!pill.installedApp && pill.installKind === "font" ? "Font installed"
                        : (pill.installAction === "updated" ? "Updated"
                        : (pill.installAction === "reinstalled" ? "Reinstalled" : "Installed")))))
                    : (pill.dragKeep ? "Drop to keep" : "Drop to install"))))
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 13 * pill.s
                font.weight: Font.Medium
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: pill.dragStage === "installing" && pill.installLine.length > 0 ? pill.installLine : pill.dragName
                color: Theme.subtle
                font.family: Theme.font
                font.pixelSize: 11 * pill.s
                elide: Text.ElideMiddle
                maximumLineCount: 1
            }
        }
    }

    Item {
        id: gameBar
        anchors.fill: parent
        enabled: pill.mode === "game"
        opacity: pill.mode === "game" ? Math.pow(pill.morphCloseness, 1.2) : 0
        visible: opacity > 0.01

        Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard } }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 18 * pill.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 9 * pill.s
            opacity: Players.has ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard } }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 26 * pill.s
                height: 26 * pill.s
                radius: 7 * pill.s
                color: Theme.tileBg
                clip: true
                Image {
                    id: artImg
                    anchors.fill: parent
                    source: Players.artUrl
                    sourceSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                Image {
                    anchors.centerIn: parent
                    width: parent.width - 8 * pill.s
                    height: parent.height - 8 * pill.s
                    source: Players.appIconFor(Players.active)
                    sourceSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                    visible: artImg.status !== Image.Ready && status === Image.Ready
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    text: Players.title
                    color: Theme.cream
                    font.family: Theme.font
                    font.pixelSize: 12.5 * pill.s
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, 220 * pill.s)
                }
                Text {
                    text: Players.artist
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 10.5 * pill.s
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, 220 * pill.s)
                    visible: text.length > 0
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: clock.hhmm
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 16 * pill.s
            font.weight: Font.DemiBold
            font.features: ({ "tnum": 1 })
        }

        RecBadge {
            id: gameRec
            anchors.right: exitChip.left
            anchors.rightMargin: 9 * pill.s
            anchors.verticalCenter: parent.verticalCenter
            s: pill.s
            dotSize: 9 * pill.s
        }

        Rectangle {
            id: exitChip
            anchors.right: parent.right
            anchors.rightMargin: 14 * pill.s
            anchors.verticalCenter: parent.verticalCenter
            width: 26 * pill.s
            height: 26 * pill.s
            radius: 8 * pill.s
            color: exitHover.hovered ? Theme.frameBg : Qt.alpha(Theme.tileBg, 0.45)
            border.width: 1
            border.color: exitHover.hovered ? Qt.alpha(Theme.onGlow, 0.5) : Theme.border
            Behavior on color { ColorAnimation { duration: Motion.pillFast } }

            GlyphIcon {
                anchors.centerIn: parent
                width: 15 * pill.s
                height: 15 * pill.s
                name: "gamepad"
                color: exitHover.hovered ? Theme.vermLit : Theme.iconDim
                stroke: 1.7
            }
            HoverHandler {
                id: exitHover
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Flags.gameMode = false
            }
            Tooltip {
                s: pill.s
                placement: "below"
                align: "right"
                title: "Exit game mode"
                desc: "Restore the desktop"
                show: exitHover.hovered
            }
        }

        Row {
            id: gameVol
            anchors.right: gameRec.visible ? gameRec.left : exitChip.left
            anchors.rightMargin: 9 * pill.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 9 * pill.s
            opacity: osd.flashing && (osd.kind === "volume" || osd.kind === "brightness" || osd.kind === "mic") ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: Motion.pillFast } }

            GlyphIcon {
                anchors.verticalCenter: parent.verticalCenter
                width: 14 * pill.s
                height: 14 * pill.s
                name: osd.kind === "brightness" ? "sun"
                    : (osd.kind === "mic" ? (osd.micMuted ? "mic-off" : "mic")
                    : (osd.muted ? "speaker-off" : "speaker"))
                color: (osd.kind === "volume" && osd.muted) || (osd.kind === "mic" && osd.micMuted) ? Theme.dim : Theme.iconDim
                stroke: 1.7
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 64 * pill.s
                height: 3 * pill.s
                radius: 1.5 * pill.s
                color: Theme.threadBg

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * (osd.kind === "brightness" ? osd.brightness
                        : (osd.kind === "mic" ? osd.micVolume : osd.volume))
                    radius: parent.radius
                    color: (osd.kind === "volume" && osd.muted) || (osd.kind === "mic" && osd.micMuted) ? Theme.vermDim : Theme.vermLit
                    Behavior on width { NumberAnimation { duration: Motion.pillFast } }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: osd.kind === "mic"
                    ? (osd.micMuted ? "off" : Math.round(osd.micVolume * 100) + "%")
                    : Math.round((osd.kind === "brightness" ? osd.brightness : osd.volume) * 100) + "%"
                color: (osd.kind === "volume" && osd.muted) || (osd.kind === "mic" && osd.micMuted) ? Theme.dim : Theme.cream
                font.family: Theme.font
                font.pixelSize: 10.5 * pill.s
                font.weight: Font.DemiBold
                font.features: ({ "tnum": 1 })
            }
        }
    }

    Item {
        id: rest
        anchors.fill: parent
        opacity: ((pill.expanded && !pill.waybar && !pill.launcherFloating) || pill.dragActive || pill.mode === "game" || (pill.mode === "toast" && !pill.waybar) || pill.mode === "quickChoose" || pill.mode === "quickCount") ? 0 : 1
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: pill.mode === "rest" ? Motion.pillFast : Math.round(260 * Motion.mult) } }

        Row {
            id: stripFace
            visible: pill.specialView === "" && pill.stripBar
            anchors.centerIn: parent
            spacing: pill.stripGap

            Rectangle {
                id: stripArt
                anchors.verticalCenter: parent.verticalCenter
                visible: pill.stripMedia
                width: pill.stripArtW
                height: pill.stripArtW
                radius: 5 * pill.s
                color: Theme.tileBg
                clip: true
                Image {
                    id: stripArtImg
                    anchors.fill: parent
                    source: Players.artUrl
                    sourceSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                Image {
                    id: stripArtIcon
                    anchors.centerIn: parent
                    width: parent.width - 8 * pill.s
                    height: parent.height - 8 * pill.s
                    source: Players.appIconFor(Players.active)
                    sourceSize: Qt.size(Math.ceil(width * 2), Math.ceil(height * 2))
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                    visible: stripArtImg.status !== Image.Ready && status === Image.Ready
                }
            }

            Text {
                id: stripTitle
                anchors.verticalCenter: parent.verticalCenter
                visible: pill.stripMedia
                text: Players.title
                width: pill.stripTitleW
                elide: Text.ElideRight
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 12.5 * pill.s
                font.weight: Font.Medium
            }

            MusicBars {
                id: stripViz
                anchors.verticalCenter: parent.verticalCenter
                visible: pill.stripMedia && Cava.active
                s: pill.s
                span: 14
            }

            RecBadge {
                id: stripRec
                anchors.verticalCenter: parent.verticalCenter
                s: pill.s
                dotSize: 9 * pill.s
            }

            Text {
                id: stripDay
                anchors.verticalCenter: parent.verticalCenter
                text: clock.weekday
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 12 * pill.s
                font.weight: Font.DemiBold
            }
            Text {
                id: stripTime
                anchors.verticalCenter: parent.verticalCenter
                text: clock.hhmm
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 17 * pill.s
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }
            Text {
                id: stripWs
                anchors.verticalCenter: parent.verticalCenter
                text: ws.activeName
                color: Theme.vermLit
                font.family: Theme.font
                font.pixelSize: 12 * pill.s
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }
            Text {
                id: stripLay
                anchors.verticalCenter: parent.verticalCenter
                text: kbLayout.code
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 12 * pill.s
                font.weight: Font.DemiBold
            }
            Row {
                id: stripBat
                anchors.verticalCenter: parent.verticalCenter
                visible: Battery.present
                spacing: 4 * pill.s
                GlyphIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Battery.charging
                    width: 11 * pill.s
                    height: 11 * pill.s
                    name: "bolt"
                    color: Battery.low ? Theme.vermLit : Theme.dim
                    stroke: 1.6
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Battery.pct + "%"
                    color: Battery.low ? Theme.vermLit : Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 12 * pill.s
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
            }
        }

        Item {
            id: waybarFace
            visible: pill.waybar
            anchors.fill: parent

            readonly property bool live: pill.waybar ? pill.mode !== "game"
                : (pill.mode === "rest" || pill.mode === "hover")
            readonly property bool open: pill.mode === "hover"
            readonly property string faceWeather: Waybar.faceOf(Flags.waybarFaceWeather)
            readonly property string faceBrightness: Waybar.faceOf(Flags.waybarFaceBrightness)
            readonly property string faceAudio: Waybar.faceOf(Flags.waybarFaceAudio)
            readonly property string faceBattery: Waybar.faceOf(Flags.waybarFaceBattery)
            readonly property string faceWifi: Waybar.faceOf(Flags.waybarFaceWifi)
            readonly property string faceMedia: Waybar.faceOf(Flags.waybarFaceMedia)
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
            readonly property int vol: sink && sink.audio
                ? Math.round(Math.max(0, Math.min(1, sink.audio.volume)) * 100) : 0

            function wsText(name) {
                return Waybar.workspaceLabel(name);
            }

            Rectangle {
                id: minimalScrim
                visible: pill.waybarBare && Flags.waybarScrim
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: pill.restH + 14 * pill.s
                gradient: Gradient {
                    GradientStop { position: 0.0; color: pill.waybarScrimTop }
                    GradientStop { position: 0.68; color: pill.waybarScrimMid }
                    GradientStop { position: 1.0; color: pill.waybarScrimBottom }
                }
                layer.enabled: visible
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, Theme.shadowOpacity * 0.55)
                    shadowBlur: 0.55
                    shadowVerticalOffset: 2 * pill.s
                }
            }

            Item {
                id: barBand
                anchors.top: parent.top
                width: parent.width
                height: pill.restH

                WaybarPanel {
                    id: leftIsland
                    visible: pill.waybarIslands
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: barLeft.left
                    anchors.leftMargin: -8 * pill.s
                    width: barLeft.width + 16 * pill.s
                    height: 28 * pill.s
                    radius: 9 * pill.s
                    color: pill.waybarPanel
                    edgeColor: pill.waybarBorder
                    veilAlpha: pill.waybarVeil
                    shadowed: true
                    shadowBlur: 0.7
                    shadowVertical: 3 * pill.s
                    shadowOpacity: pill.waybarShadowOpacity
                }

                WaybarPanel {
                    id: clockIsland
                    visible: pill.waybarIslands
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: clockItem.width + 24 * pill.s
                    height: 28 * pill.s
                    radius: 9 * pill.s
                    color: pill.waybarPanel
                    edgeColor: pill.waybarBorder
                    veilAlpha: pill.waybarVeil
                    shadowed: true
                    shadowBlur: 0.7
                    shadowVertical: 3 * pill.s
                    shadowOpacity: pill.waybarShadowOpacity
                }

                WaybarPanel {
                    id: rightIsland
                    visible: pill.waybarIslands
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: barRight.right
                    anchors.rightMargin: -8 * pill.s
                    width: barRight.width + 16 * pill.s
                    height: 28 * pill.s
                    radius: 9 * pill.s
                    color: pill.waybarPanel
                    edgeColor: pill.waybarBorder
                    veilAlpha: pill.waybarVeil
                    shadowed: true
                    shadowBlur: 0.7
                    shadowVertical: 3 * pill.s
                    shadowOpacity: pill.waybarShadowOpacity
                }

                SeamlessBar {
                    visible: pill.waybarRail
                    anchors.fill: parent
                    leftWidth: barLeft.width + 30 * pill.s
                    rightWidth: barRight.width + 30 * pill.s
                    radius: 14 * pill.s
                    swoosh: 28 * pill.s
                    color: pill.waybarPanel
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: Qt.rgba(0, 0, 0, pill.waybarShadowOpacity)
                        shadowBlur: 0.7
                        shadowVerticalOffset: 3 * pill.s
                    }
                }

                WaybarPanel {
                    id: clockPlate
                    visible: pill.waybarRail
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 8 * pill.s
                    width: clockItem.width + 34 * pill.s
                    height: pill.restH - 8 * pill.s
                    radius: height / 2
                    color: pill.waybarPanel
                    edgeColor: pill.waybarBorder
                    veilAlpha: pill.waybarVeil
                    shadowed: true
                    shadowBlur: 0.7
                    shadowVertical: 3 * pill.s
                    shadowOpacity: pill.waybarShadowOpacity
                }

                WaybarPanel {
                    id: capsulePanel
                    visible: pill.waybarCapsule
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: pill.waybarCapsuleTop
                    width: Math.min(parent.width - 24 * pill.s,
                        Math.max(pill.waybarCapsuleMinShare * parent.width,
                            barLeft.implicitWidth + clockItem.width
                            + barRight.implicitWidth + (44 + 36 * pill.waybarDens) * pill.s))
                    height: pill.waybarCapsuleH
                    radius: height / 2
                    color: pill.waybarPanel
                    edgeColor: pill.waybarBorder
                    veilAlpha: pill.waybarVeil
                    shadowed: true
                    shadowBlur: 0.7
                    shadowVertical: 3 * pill.s
                    shadowOpacity: pill.waybarShadowOpacity
                    Behavior on width {
                        NumberAnimation {
                            duration: Motion.pillGlide
                            easing.type: Motion.pillEase
                            easing.bezierCurve: Motion.morphCurve
                        }
                    }
                }

                Row {
                    id: barLeft
                    anchors.left: pill.waybarCapsule ? capsulePanel.left : parent.left
                    anchors.leftMargin: (pill.waybarCapsule ? 22 : (pill.waybarIslands ? 16 : 10)) * pill.s * pill.waybarDens
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: (pill.waybarCapsule ? 16 : 13) * pill.s * pill.waybarDens

                    Item {
                        id: wsBlock
                        anchors.verticalCenter: parent.verticalCenter
                        width: pill.specialView !== "" ? wsSpecialChip.width : wsRow.implicitWidth
                        height: pill.specialView !== "" ? wsSpecialChip.height : wsRow.implicitHeight

                        Rectangle {
                            id: wsSpecialChip
                            visible: pill.specialView !== ""
                            width: wsSpecialRow.implicitWidth + 16 * pill.s
                            height: 22 * pill.s
                            radius: 6 * pill.s
                            color: Qt.alpha(Theme.vermLit, 0.16)
                            border.width: 1
                            border.color: Qt.alpha(Theme.vermLit, 0.42)

                            Row {
                                id: wsSpecialRow
                                anchors.centerIn: parent
                                spacing: 5 * pill.s

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: pill.specialView
                                    color: Theme.cream
                                    font.family: Theme.font
                                    font.pixelSize: 11.5 * pill.s
                                    font.weight: Font.DemiBold
                                }
                            }
                        }

                        Row {
                            id: wsRow
                            visible: pill.specialView === ""
                            anchors.centerIn: parent
                            spacing: (pill.waybarRail ? 4 : 1) * pill.s * pill.waybarDens

                            Repeater {
                                model: Wm.workspacesFor(pill.screenName)

                                delegate: Item {
                                    id: wsBtn
                                    required property var modelData

                                    readonly property bool isActive: String(modelData.name) === Wm.activeWorkspaceName(pill.screenName)
                                    readonly property bool occupied: {
                                        const wins = Wm.windows;
                                        for (let i = 0; i < wins.length; i++) {
                                            const w = wins[i];
                                            if (w && w.workspace && String(w.workspace.name) === String(modelData.name))
                                                return true;
                                        }
                                        return false;
                                    }

                                    width: pill.waybarRail
                                        ? 25 * pill.s
                                        : Math.max(19 * pill.s, wsNum.implicitWidth + 12 * pill.s)
                                    height: 22 * pill.s

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 5 * pill.s
                                        color: (wsBtn.isActive && pill.waybarRail) ? Theme.cream
                                            : (wsArea.containsMouse ? Qt.alpha(Theme.cream, 0.1) : "transparent")
                                    }
                                    Text {
                                        id: wsNum
                                        anchors.centerIn: parent
                                        text: waybarFace.wsText(modelData.name)
                                        color: (wsBtn.isActive && pill.waybarRail) ? Theme.tileBg
                                            : (wsBtn.isActive ? Theme.accent
                                                : Qt.alpha(Theme.accent, wsBtn.occupied ? 0.65 : 0.4))
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12.5 * pill.s
                                        font.weight: wsBtn.isActive ? Font.Bold : Font.Medium
                                    }
                                    MouseArea {
                                        id: wsArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: waybarFace.live
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Wm.activateWorkspace(modelData)
                                        onWheel: (event) => {
                                            const list = Wm.workspacesFor(pill.screenName);
                                            if (!list || list.length < 2)
                                                return;
                                            const cur = Wm.activeWorkspaceName(pill.screenName);
                                            let idx = list.findIndex(function(w) { return String(w.name) === String(cur); });
                                            if (idx < 0) idx = 0;
                                            const dir = event.angleDelta.y > 0 ? -1 : 1;
                                            Wm.activateWorkspace(list[(idx + dir + list.length) % list.length]);
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        id: loadModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftLoad ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Flags.waybarShowLoad
                        width: loadRow.implicitWidth
                        height: loadRow.implicitHeight

                        Row {
                            id: loadRow
                            spacing: 11 * pill.s * pill.waybarDens

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "CPU " + Sysmon.cpu + "%"
                                color: loadArea.containsMouse ? Theme.cream : Theme.iconDim
                                font.family: Theme.fontMono
                                font.pixelSize: 12 * pill.s
                                font.weight: Font.Medium
                                font.features: { "tnum": 1 }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "RAM " + Sysmon.memUsedGb.toFixed(1) + "G"
                                color: loadArea.containsMouse ? Theme.cream : Theme.iconDim
                                font.family: Theme.fontMono
                                font.pixelSize: 12 * pill.s
                                font.weight: Font.Medium
                                font.features: { "tnum": 1 }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: Sysmon.cpuTemp >= 0
                                text: Sysmon.cpuTemp + "°C"
                                color: loadArea.containsMouse ? Theme.cream
                                    : (Sysmon.cpuTemp >= 85 ? Theme.vermLit : Theme.iconDim)
                                font.family: Theme.fontMono
                                font.pixelSize: 12 * pill.s
                                font.weight: Font.Medium
                                font.features: { "tnum": 1 }
                            }
                        }

                        MouseArea {
                            id: loadArea
                            onPressed: (mouse) => {
                                loadModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    loadModule._pressFX = loadModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = loadModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!loadModule._dragging) {
                                    if (Math.abs(fx - loadModule._pressFX) < 14 * pill.s)
                                        return;
                                    loadModule._pressIX = loadModule.x;
                                    loadModule.z = 999;
                                    loadModule.opacity = 0.85;
                                    loadModule._dragging = true;
                                    loadModule._suppressClick = true;
                                }
                                loadModule.x = loadModule._pressIX + (fx - loadModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!loadModule._dragging)
                                    return;
                                var cx = loadModule.mapToItem(null, loadModule.width / 2, 0).x;
                                Flags.waybarLeftLoad = cx < waybarFace.width / 2;
                                loadModule.z = 0;
                                loadModule.opacity = 1;
                                loadModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (loadModule._suppressClick) { loadModule._suppressClick = false; return; }
                                pill.requestWaybarSurface("sysmon", loadModule, "left")
                            }
                        }

                    }
                }

                Item {
                    id: clockItem
                    anchors.horizontalCenter: pill.waybarCapsule
                        ? capsulePanel.horizontalCenter : parent.horizontalCenter
                    anchors.verticalCenter: pill.waybarRail
                        ? clockPlate.verticalCenter : parent.verticalCenter
                    width: barClock.implicitWidth
                    height: barClock.implicitHeight

                    Text {
                        id: barClock
                        anchors.centerIn: parent
                        text: clock.hhmm
                        color: Theme.cream
                        font.family: Theme.fontMono
                        font.pixelSize: 13.5 * pill.s
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                    }

                    MouseArea {
                        id: clockArea
                        anchors.centerIn: parent
                        width: barClock.implicitWidth + 16 * pill.s
                        height: 22 * pill.s
                        hoverEnabled: true
                        enabled: waybarFace.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestWaybarSurface("calendar", clockItem, "center")
                    }

                }

                Row {
                    id: barRight
                    anchors.right: pill.waybarCapsule ? capsulePanel.right : parent.right
                    anchors.rightMargin: (pill.waybarCapsule ? 22 : (pill.waybarIslands ? 16 : 10)) * pill.s * pill.waybarDens
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: (pill.waybarCapsule ? 16 : 13) * pill.s * pill.waybarDens

                    Item {
                        id: recModule
                        z: 30
                        anchors.verticalCenter: parent.verticalCenter
                        visible: ScreenRec.recording
                        width: recBadgeBar.contentWidth + 16 * pill.s
                        height: 22 * pill.s
                        property string hoverElapsed: ""

                        Rectangle {
                            id: recChip
                            anchors.fill: parent
                            radius: height / 2
                            color: Qt.alpha(Theme.verm, recArea.containsMouse ? 0.28 : 0.16)
                            border.width: 1
                            border.color: Qt.alpha(Theme.verm, recArea.containsMouse ? 0.62 : 0.36)
                            Behavior on color { ColorAnimation { duration: Motion.pillFast } }
                        }

                        RecBadge {
                            id: recBadgeBar
                            anchors.centerIn: parent
                            s: pill.s
                            dotSize: 7 * pill.s
                            spacing: 5 * pill.s
                        }

                        MouseArea {
                            id: recArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: waybarFace.live
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onContainsMouseChanged: recModule.hoverElapsed = containsMouse
                                ? ScreenRec.elapsedLabel : ""
                            onClicked: (e) => {
                                if (e.button === Qt.RightButton) {
                                    ScreenRec.stop();
                                    return;
                                }
                                pill.requestWaybarSurface("recorder", recModule, "right");
                            }
                        }

                        Tooltip {
                            s: pill.s
                            placement: "below"
                            align: "right"
                            title: "Recording"
                            desc: (recModule.hoverElapsed.length > 0
                                ? recModule.hoverElapsed : ScreenRec.elapsedLabel)
                                + " · Click to open · Right-click to stop"
                            show: recArea.containsMouse
                        }
                    }

                    Row {
                        id: barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: parent.spacing

                    Item {
                        id: weatherModule

                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftWeather ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Weather.ready && Flags.waybarShowWeather
                        width: barWeatherRow.implicitWidth
                        height: 15 * pill.s

                        Component.onCompleted: Weather.needed = true

                        Row {
                            id: barWeatherRow
                            anchors.centerIn: parent
                            spacing: 4 * pill.s * pill.waybarDens

                            GlyphIcon {
                                visible: waybarFace.faceWeather !== "text"
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14 * pill.s
                                height: 14 * pill.s
                                name: Weather.glyphFor(Weather.codeNow, Weather.isDay)
                                color: barWeatherArea.containsMouse ? Theme.cream : Theme.iconDim
                                stroke: 1.7
                            }
                            Text {
                                visible: waybarFace.faceWeather !== "glyph"
                                anchors.verticalCenter: parent.verticalCenter
                                text: Weather.tempNow + "°"
                                color: barWeatherArea.containsMouse ? Theme.cream : Theme.iconDim
                                font.family: Theme.fontMono
                                font.pixelSize: 12 * pill.s
                                font.weight: Font.Medium
                                font.features: { "tnum": 1 }
                            }
                        }

                        MouseArea {
                            id: barWeatherArea
                            onPressed: (mouse) => {
                                weatherModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    weatherModule._pressFX = weatherModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = weatherModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!weatherModule._dragging) {
                                    if (Math.abs(fx - weatherModule._pressFX) < 14 * pill.s)
                                        return;
                                    weatherModule._pressIX = weatherModule.x;
                                    weatherModule.z = 999;
                                    weatherModule.opacity = 0.85;
                                    weatherModule._dragging = true;
                                    weatherModule._suppressClick = true;
                                }
                                weatherModule.x = weatherModule._pressIX + (fx - weatherModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!weatherModule._dragging)
                                    return;
                                var cx = weatherModule.mapToItem(null, weatherModule.width / 2, 0).x;
                                Flags.waybarLeftWeather = cx < waybarFace.width / 2;
                                weatherModule.z = 0;
                                weatherModule.opacity = 1;
                                weatherModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (weatherModule._suppressClick) { weatherModule._suppressClick = false; return; }
                                pill.requestWaybarSurface("weather", weatherModule, "right")
                            }
                        }

                    }

                    Item {
                        id: brightnessModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftBrightness ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Backlight.present && Flags.waybarShowBrightness
                        width: brightRow.implicitWidth
                        height: 15 * pill.s

                        Row {
                            id: brightRow
                            anchors.centerIn: parent
                            spacing: 4 * pill.s * pill.waybarDens

                            GlyphIcon {
                                visible: waybarFace.faceBrightness !== "text"
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14 * pill.s
                                height: 14 * pill.s
                                name: "sun"
                                color: brightArea.containsMouse ? Theme.cream : Theme.iconDim
                                stroke: 1.7
                            }
                            Text {
                                visible: waybarFace.faceBrightness !== "glyph"
                                anchors.verticalCenter: parent.verticalCenter
                                text: Math.round(Backlight.brightness * 100) + "%"
                                color: brightArea.containsMouse ? Theme.cream : Theme.iconDim
                                font.family: Theme.fontMono
                                font.pixelSize: 12 * pill.s
                                font.weight: Font.Medium
                                font.features: { "tnum": 1 }
                            }
                        }

                        MouseArea {
                            id: brightArea
                            onPressed: (mouse) => {
                                brightnessModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    brightnessModule._pressFX = brightnessModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = brightnessModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!brightnessModule._dragging) {
                                    if (Math.abs(fx - brightnessModule._pressFX) < 14 * pill.s)
                                        return;
                                    brightnessModule._pressIX = brightnessModule.x;
                                    brightnessModule.z = 999;
                                    brightnessModule.opacity = 0.85;
                                    brightnessModule._dragging = true;
                                    brightnessModule._suppressClick = true;
                                }
                                brightnessModule.x = brightnessModule._pressIX + (fx - brightnessModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!brightnessModule._dragging)
                                    return;
                                var cx = brightnessModule.mapToItem(null, brightnessModule.width / 2, 0).x;
                                Flags.waybarLeftBrightness = cx < waybarFace.width / 2;
                                brightnessModule.z = 0;
                                brightnessModule.opacity = 1;
                                brightnessModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            onWheel: (event) => {
                                Backlight.adjust(event.angleDelta.y > 0 ? 5 : -5);
                            }
                        }

                    }

                    Item {
                        id: audioModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftAudio ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Flags.waybarShowAudio
                        width: barAudioRow.implicitWidth
                        height: 16 * pill.s

                        Row {
                            id: barAudioRow
                            anchors.centerIn: parent
                            spacing: 3 * pill.s * pill.waybarDens

                            GlyphIcon {
                                visible: waybarFace.faceAudio !== "text"
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14 * pill.s
                                height: 14 * pill.s
                                name: waybarFace.muted ? "speaker-off" : "speaker"
                                color: (waybarFace.muted || barAudioArea.containsMouse) ? Theme.vermLit : Theme.iconDim
                                stroke: 1.7
                            }
                            Text {
                                visible: waybarFace.faceAudio !== "glyph"
                                anchors.verticalCenter: parent.verticalCenter
                                text: waybarFace.vol + "%"
                                color: barAudioArea.containsMouse ? Theme.cream : (waybarFace.muted ? Theme.vermLit : Theme.iconDim)
                                font.family: Theme.fontMono
                                font.pixelSize: 12 * pill.s
                                font.weight: Font.Medium
                                font.features: { "tnum": 1 }
                            }
                        }

                        MouseArea {
                            id: barAudioArea
                            onPressed: (mouse) => {
                                audioModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    audioModule._pressFX = audioModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = audioModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!audioModule._dragging) {
                                    if (Math.abs(fx - audioModule._pressFX) < 14 * pill.s)
                                        return;
                                    audioModule._pressIX = audioModule.x;
                                    audioModule.z = 999;
                                    audioModule.opacity = 0.85;
                                    audioModule._dragging = true;
                                    audioModule._suppressClick = true;
                                }
                                audioModule.x = audioModule._pressIX + (fx - audioModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!audioModule._dragging)
                                    return;
                                var cx = audioModule.mapToItem(null, audioModule.width / 2, 0).x;
                                Flags.waybarLeftAudio = cx < waybarFace.width / 2;
                                audioModule.z = 0;
                                audioModule.opacity = 1;
                                audioModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (audioModule._suppressClick) { audioModule._suppressClick = false; return; }
                                if (e.button === Qt.RightButton) {
                                    if (waybarFace.sink && waybarFace.sink.audio)
                                        waybarFace.sink.audio.muted = !waybarFace.sink.audio.muted;
                                    return;
                                }
                                pill.requestWaybarSurface("sound", audioModule, "right");
                            }
                            onWheel: (e) => {
                                if (waybarFace.sink && waybarFace.sink.audio) {
                                    const step = e.angleDelta.y > 0 ? 0.05 : -0.05;
                                    waybarFace.sink.audio.volume = Math.max(0, Math.min(1, waybarFace.sink.audio.volume + step));
                                }
                            }
                        }

                    }

                    Item {
                        id: battModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftBattery ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Battery.present && Flags.waybarShowBattery
                        width: barBattRow.implicitWidth
                        height: 16 * pill.s

                        readonly property string etaDesc: {
                            var w = Battery.rateW || 0;
                            if (w <= 0)
                                return Battery.charging ? "Charging" : "Discharging";
                            var wh = Battery.capacityWh * Battery.frac;
                            var remain = Battery.charging ? Math.max(0, Battery.capacityWh - wh) : wh;
                            var mins = Math.round(remain / w * 60);
                            var t = mins >= 60 ? Math.floor(mins / 60) + "h " + (mins % 60) + "m" : mins + "m";
                            return w.toFixed(1) + "W · " + (Battery.charging ? "~" + t + " to full" : "~" + t + " left");
                        }

                        Row {
                            id: barBattRow
                            anchors.centerIn: parent
                            spacing: 3 * pill.s * pill.waybarDens

                            BatteryGlyph {
                                visible: waybarFace.faceBattery !== "text"
                                anchors.verticalCenter: parent.verticalCenter
                                s: pill.s
                                frac: Battery.frac
                                charging: Battery.charging
                                low: Battery.low
                                color: Battery.low ? Theme.vermLit
                                    : (Battery.charging ? Theme.flameGlow : Theme.iconDim)
                            }
                            Text {
                                visible: waybarFace.faceBattery !== "glyph"
                                anchors.verticalCenter: parent.verticalCenter
                                text: Battery.pct + "%"
                                color: Battery.low ? Theme.vermLit
                                    : (Battery.charging ? Theme.flameGlow : (battArea.containsMouse ? Theme.cream : Theme.iconDim))
                                font.family: Theme.fontMono
                                font.pixelSize: 12 * pill.s
                                font.weight: Battery.charging ? Font.DemiBold : Font.Medium
                                font.features: { "tnum": 1 }
                            }
                        }

                        MouseArea {
                            id: battArea
                            onPressed: (mouse) => {
                                battModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    battModule._pressFX = battModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = battModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!battModule._dragging) {
                                    if (Math.abs(fx - battModule._pressFX) < 14 * pill.s)
                                        return;
                                    battModule._pressIX = battModule.x;
                                    battModule.z = 999;
                                    battModule.opacity = 0.85;
                                    battModule._dragging = true;
                                    battModule._suppressClick = true;
                                }
                                battModule.x = battModule._pressIX + (fx - battModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!battModule._dragging)
                                    return;
                                var cx = battModule.mapToItem(null, battModule.width / 2, 0).x;
                                Flags.waybarLeftBattery = cx < waybarFace.width / 2;
                                battModule.z = 0;
                                battModule.opacity = 1;
                                battModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (battModule._suppressClick) { battModule._suppressClick = false; return; }
                                pill.requestWaybarSurface("battery", battModule, "right")
                            }
                        }

                    }

                    Item {
                        id: awakeModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftAwake ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Flags.waybarShowAwake
                        width: 15 * pill.s
                        height: 15 * pill.s

                        GlyphIcon {
                            anchors.fill: parent
                            name: "eye-off"
                            color: Flags.keepAwake ? Theme.vermLit
                                : (awakeArea.containsMouse ? Theme.cream : Qt.alpha(Theme.iconDim, 0.75))
                            stroke: 1.7
                        }

                        MouseArea {
                            id: awakeArea
                            onPressed: (mouse) => {
                                awakeModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    awakeModule._pressFX = awakeModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = awakeModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!awakeModule._dragging) {
                                    if (Math.abs(fx - awakeModule._pressFX) < 14 * pill.s)
                                        return;
                                    awakeModule._pressIX = awakeModule.x;
                                    awakeModule.z = 999;
                                    awakeModule.opacity = 0.85;
                                    awakeModule._dragging = true;
                                    awakeModule._suppressClick = true;
                                }
                                awakeModule.x = awakeModule._pressIX + (fx - awakeModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!awakeModule._dragging)
                                    return;
                                var cx = awakeModule.mapToItem(null, awakeModule.width / 2, 0).x;
                                Flags.waybarLeftAwake = cx < waybarFace.width / 2;
                                awakeModule.z = 0;
                                awakeModule.opacity = 1;
                                awakeModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (awakeModule._suppressClick) { awakeModule._suppressClick = false; return; }
                                Flags.keepAwake = !Flags.keepAwake
                            }
                        }

                    }

                    Item {
                        id: layoutModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftLayout ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Flags.waybarShowLayout && kbLayout.code.length > 0
                        width: layoutText.implicitWidth
                        height: 15 * pill.s

                        Text {
                            id: layoutText
                            anchors.centerIn: parent
                            text: kbLayout.code
                            color: layoutArea.containsMouse ? Theme.cream : Theme.dim
                            font.family: Theme.fontMono
                            font.pixelSize: 11.5 * pill.s
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: layoutArea
                            onPressed: (mouse) => {
                                layoutModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    layoutModule._pressFX = layoutModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = layoutModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!layoutModule._dragging) {
                                    if (Math.abs(fx - layoutModule._pressFX) < 14 * pill.s)
                                        return;
                                    layoutModule._pressIX = layoutModule.x;
                                    layoutModule.z = 999;
                                    layoutModule.opacity = 0.85;
                                    layoutModule._dragging = true;
                                    layoutModule._suppressClick = true;
                                }
                                layoutModule.x = layoutModule._pressIX + (fx - layoutModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!layoutModule._dragging)
                                    return;
                                var cx = layoutModule.mapToItem(null, layoutModule.width / 2, 0).x;
                                Flags.waybarLeftLayout = cx < waybarFace.width / 2;
                                layoutModule.z = 0;
                                layoutModule.opacity = 1;
                                layoutModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                        }

                    }

                    Item {
                        id: wifiModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftWifi ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: pill.wifiDev !== null && Flags.waybarShowWifi
                        width: wifiRow.implicitWidth
                        height: 15 * pill.s

                        Row {
                            id: wifiRow
                            anchors.centerIn: parent
                            spacing: 4 * pill.s * pill.waybarDens

                            WifiGlyph {
                                visible: waybarFace.faceWifi !== "text"
                                anchors.verticalCenter: parent.verticalCenter
                                s: pill.s
                                level: pill.wifiLevel
                                on: pill.wifiOn
                                stroke: 1.7
                            }
                            Text {
                                visible: waybarFace.faceWifi !== "glyph" && pill.wifiOn && pill.wifiActive !== null
                                    && (pill.wifiActive.name || "").length > 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, 110 * pill.s)
                                text: pill.wifiActive ? (pill.wifiActive.name || "") : ""
                                color: barWifiArea.containsMouse ? Theme.cream : Theme.iconDim
                                font.family: Theme.fontMono
                                font.pixelSize: 11.5 * pill.s
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: barWifiArea
                            onPressed: (mouse) => {
                                wifiModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    wifiModule._pressFX = wifiModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = wifiModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!wifiModule._dragging) {
                                    if (Math.abs(fx - wifiModule._pressFX) < 14 * pill.s)
                                        return;
                                    wifiModule._pressIX = wifiModule.x;
                                    wifiModule.z = 999;
                                    wifiModule.opacity = 0.85;
                                    wifiModule._dragging = true;
                                    wifiModule._suppressClick = true;
                                }
                                wifiModule.x = wifiModule._pressIX + (fx - wifiModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!wifiModule._dragging)
                                    return;
                                var cx = wifiModule.mapToItem(null, wifiModule.width / 2, 0).x;
                                Flags.waybarLeftWifi = cx < waybarFace.width / 2;
                                wifiModule.z = 0;
                                wifiModule.opacity = 1;
                                wifiModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (wifiModule._suppressClick) { wifiModule._suppressClick = false; return; }
                                if (e.button === Qt.RightButton) {
                                    if (typeof Networking !== "undefined" && Networking)
                                        Networking.wifiEnabled = !Networking.wifiEnabled;
                                    return;
                                }
                                pill.requestWaybarSurface("wifi", wifiModule, "right");
                            }
                        }

                    }

                    Item {
                        id: btModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftBluetooth ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: pill.btAdapter !== null && Flags.waybarShowBluetooth
                        width: 15 * pill.s
                        height: 15 * pill.s

                        GlyphIcon {
                            anchors.fill: parent
                            name: "bluetooth"
                            color: barBtArea.containsMouse ? Theme.cream
                                : (pill.btOn ? Theme.iconDim : Qt.alpha(Theme.iconDim, 0.4))
                            stroke: 1.7
                        }

                        MouseArea {
                            id: barBtArea
                            onPressed: (mouse) => {
                                btModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    btModule._pressFX = btModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = btModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!btModule._dragging) {
                                    if (Math.abs(fx - btModule._pressFX) < 14 * pill.s)
                                        return;
                                    btModule._pressIX = btModule.x;
                                    btModule.z = 999;
                                    btModule.opacity = 0.85;
                                    btModule._dragging = true;
                                    btModule._suppressClick = true;
                                }
                                btModule.x = btModule._pressIX + (fx - btModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!btModule._dragging)
                                    return;
                                var cx = btModule.mapToItem(null, btModule.width / 2, 0).x;
                                Flags.waybarLeftBluetooth = cx < waybarFace.width / 2;
                                btModule.z = 0;
                                btModule.opacity = 1;
                                btModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (btModule._suppressClick) { btModule._suppressClick = false; return; }
                                if (e.button === Qt.RightButton) {
                                    if (pill.btAdapter)
                                        pill.btAdapter.enabled = !pill.btAdapter.enabled;
                                    return;
                                }
                                pill.requestWaybarSurface("bt", btModule, "right");
                            }
                        }

                    }

                    Item {
                        id: trayModule
                        parent: Flags.waybarLeftTray ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Flags.waybarShowTray && trayItem.implicitWidth > 0
                        width: trayItem.implicitWidth
                        height: trayItem.implicitHeight

                        Tray {
                            id: trayItem
                            s: pill.s
                            barWindow: pill.barWindow
                            anchors.centerIn: parent
                        }
                    }

                    Item {
                        id: inboxModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftInbox ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Flags.waybarShowInbox
                        width: 16 * pill.s
                        height: 16 * pill.s

                        GlyphIcon {
                            anchors.fill: parent
                            name: "inbox"
                            color: Flags.dnd ? Theme.vermLit
                                : (barInboxArea.containsMouse ? Theme.cream : Theme.iconDim)
                            stroke: 1.7
                        }
                        Rectangle {
                            visible: Notifs.unread > 0
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.topMargin: -2 * pill.s
                            anchors.rightMargin: -2 * pill.s
                            width: 5 * pill.s
                            height: 5 * pill.s
                            radius: width / 2
                            color: Theme.flameGlow
                        }

                        MouseArea {
                            id: barInboxArea
                            onPressed: (mouse) => {
                                inboxModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    inboxModule._pressFX = inboxModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = inboxModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!inboxModule._dragging) {
                                    if (Math.abs(fx - inboxModule._pressFX) < 14 * pill.s)
                                        return;
                                    inboxModule._pressIX = inboxModule.x;
                                    inboxModule.z = 999;
                                    inboxModule.opacity = 0.85;
                                    inboxModule._dragging = true;
                                    inboxModule._suppressClick = true;
                                }
                                inboxModule.x = inboxModule._pressIX + (fx - inboxModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!inboxModule._dragging)
                                    return;
                                var cx = inboxModule.mapToItem(null, inboxModule.width / 2, 0).x;
                                Flags.waybarLeftInbox = cx < waybarFace.width / 2;
                                inboxModule.z = 0;
                                inboxModule.opacity = 1;
                                inboxModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (inboxModule._suppressClick) { inboxModule._suppressClick = false; return; }
                                if (e.button === Qt.RightButton) {
                                    Flags.dnd = !Flags.dnd;
                                    return;
                                }
                                pill.requestWaybarSurface("link", inboxModule, "right");
                            }
                        }

                    }

                    Item {
                        id: mediaModule
                        property bool _dragging: false
                        property bool _suppressClick: false
                        property real _pressFX: 0
                        property real _pressIX: 0
                        parent: Flags.waybarLeftMedia ? barLeft : barRightMods
                        anchors.verticalCenter: parent.verticalCenter
                        visible: pill.hasMedia && Flags.waybarShowMedia
                        width: mediaRow.implicitWidth
                        height: 16 * pill.s

                        Row {
                            id: mediaRow
                            anchors.centerIn: parent
                            spacing: 4 * pill.s * pill.waybarDens

                            GlyphIcon {
                                visible: waybarFace.faceMedia !== "text"
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14 * pill.s
                                height: 14 * pill.s
                                name: Players.playing ? "pause" : "play"
                                color: barMediaArea.containsMouse ? Theme.cream : Theme.iconDim
                                stroke: 1.7
                            }
                            Text {
                                visible: waybarFace.faceMedia !== "glyph" && Players.title.length > 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, 90 * pill.s)
                                text: Players.artist.length > 0
                                    ? Players.artist + " — " + Players.title
                                    : Players.title
                                color: barMediaArea.containsMouse ? Theme.cream : Theme.iconDim
                                font.family: Theme.fontMono
                                font.pixelSize: 11.5 * pill.s
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: barMediaArea
                            onPressed: (mouse) => {
                                mediaModule._suppressClick = false;
                                if (mouse.button === Qt.LeftButton)
                                    mediaModule._pressFX = mediaModule.mapToItem(null, mouse.x, mouse.y).x;
                            }
                            onPositionChanged: (mouse) => {
                                if (!(mouse.buttons & Qt.LeftButton))
                                    return;
                                var fx = mediaModule.mapToItem(null, mouse.x, mouse.y).x;
                                if (!mediaModule._dragging) {
                                    if (Math.abs(fx - mediaModule._pressFX) < 14 * pill.s)
                                        return;
                                    mediaModule._pressIX = mediaModule.x;
                                    mediaModule.z = 999;
                                    mediaModule.opacity = 0.85;
                                    mediaModule._dragging = true;
                                    mediaModule._suppressClick = true;
                                }
                                mediaModule.x = mediaModule._pressIX + (fx - mediaModule._pressFX);
                            }
                            onReleased: (mouse) => {
                                if (!mediaModule._dragging)
                                    return;
                                var cx = mediaModule.mapToItem(null, mediaModule.width / 2, 0).x;
                                Flags.waybarLeftMedia = cx < waybarFace.width / 2;
                                mediaModule.z = 0;
                                mediaModule.opacity = 1;
                                mediaModule._dragging = false;
                            }
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (mediaModule._suppressClick) { mediaModule._suppressClick = false; return; }
                                pill.requestWaybarSurface("media", mediaModule, "right")
                            }
                        }

                    }
                    }

                    Item {
                        id: chevronModule
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16 * pill.s
                        height: 16 * pill.s

                        GlyphIcon {
                            anchors.fill: parent
                            name: waybarFace.open ? "chevron-up" : "chevron-down"
                            color: chevronArea.containsMouse ? Theme.cream : Theme.iconDim
                            stroke: 1.7
                        }

                        MouseArea {
                            id: chevronArea
                            anchors.fill: parent
                            anchors.margins: -5 * pill.s
                            hoverEnabled: true
                            enabled: waybarFace.live
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (pill.surfaceOpen) {
                                    pill.closeWaybarDrawer();
                                    pill.requestClose();
                                } else if (waybarFace.open) {
                                    pill.closeWaybarDrawer();
                                } else {
                                    pill.hoverLatch = true;
                                    pill.expandLatch = true;
                                }
                            }
                        }

                    }
                }
            }
        }

        TextMetrics {
            id: stripTitleMetrics
            text: Players.title
            font.family: Theme.font
            font.pixelSize: 12.5 * pill.s
            font.weight: Font.Medium
        }

        Row {
            id: restRow
            visible: !pill.stripBar && !pill.waybar
            anchors.centerIn: parent
            spacing: 9 * pill.s
            RecBadge {
                id: restRec
                anchors.verticalCenter: parent.verticalCenter
                visible: ScreenRec.recording && pill.specialView === ""
                s: pill.s
            }
            Item {
                id: restClock
                readonly property bool barsOn: Flags.musicViz && Cava.active
                readonly property bool slotUsed: barsOn || Flags.clockIcon
                visible: pill.specialView === "" && Flags.mainDisplay === "minimal" && slotUsed
                anchors.verticalCenter: parent.verticalCenter
                width: 17 * pill.s
                height: 17 * pill.s

                GlyphIcon {
                    anchors.centerIn: parent
                    opacity: (Flags.clockIcon && !restClock.barsOn) ? 1 : 0
                    visible: opacity > 0
                    width: 17 * pill.s
                    height: 17 * pill.s
                    name: "clock"
                    color: Theme.cream
                    stroke: 1.7
                    Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard } }
                }

                MusicBars {
                    id: musicBars
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    s: pill.s
                    visible: restClock.barsOn
                    opacity: restClock.barsOn ? 1 : 0
                    scale: restClock.barsOn ? 1 : 0.7
                    Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard } }
                    Behavior on scale { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard } }
                }
            }
            Text {
                visible: pill.specialView === "" && Flags.mainDisplay === "minimal"
                anchors.verticalCenter: parent.verticalCenter
                text: clock.hhmm
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 16 * pill.s
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }
            Text {
                visible: pill.specialView === "" && Flags.mainDisplay === "classic"
                anchors.verticalCenter: parent.verticalCenter
                text: clock.date
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 11 * pill.s
                font.weight: Font.DemiBold
            }
            Text {
                visible: pill.specialView === "" && Flags.mainDisplay === "classic"
                anchors.verticalCenter: parent.verticalCenter
                text: clock.hhmm
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 16 * pill.s
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }
            Text {
                visible: pill.specialView === "" && Flags.mainDisplay === "system"
                anchors.verticalCenter: parent.verticalCenter
                text: clock.weekday
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 11 * pill.s
                font.weight: Font.DemiBold
            }
            Text {
                visible: pill.specialView === "" && Flags.mainDisplay === "system"
                anchors.verticalCenter: parent.verticalCenter
                text: clock.hhmm
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 15 * pill.s
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }
            Text {
                visible: pill.specialView === "" && Flags.mainDisplay === "system"
                    && ws.activeName !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: ws.activeName
                color: Theme.vermLit
                font.family: Theme.font
                font.pixelSize: 11 * pill.s
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
            }
            Text {
                visible: pill.specialView === "" && Flags.mainDisplay === "system"
                anchors.verticalCenter: parent.verticalCenter
                text: kbLayout.code
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 11 * pill.s
                font.weight: Font.DemiBold
            }
            Row {
                visible: pill.specialView === "" && Flags.mainDisplay === "system"
                    && Battery.present
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3 * pill.s
                GlyphIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Battery.charging
                    width: 10 * pill.s
                    height: 10 * pill.s
                    name: "bolt"
                    color: Battery.low ? Theme.vermLit : Theme.dim
                    stroke: 1.6
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Battery.pct + "%"
                    color: Battery.low ? Theme.vermLit : Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 11 * pill.s
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
            }
            Text {
                visible: pill.specialView !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: pill.specialView
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 16 * pill.s
                font.weight: Font.DemiBold
            }

            Item {
                id: statusFace
                visible: pill.specialView === "" && Flags.mainDisplay === "status"
                anchors.verticalCenter: parent.verticalCenter

                readonly property real gap: 20 * pill.s
                readonly property real clusterGap: 10 * pill.s
                readonly property real wifiNudge: 4 * pill.s
                implicitWidth: statusWss.implicitWidth + 2 * gap + statusTime.implicitWidth + statusPair.implicitWidth
                implicitHeight: Math.max(16 * pill.s, statusTime.implicitHeight, statusPair.implicitHeight)
                width: implicitWidth
                height: implicitHeight

                Workspaces {
                    id: statusWss
                    variant: "bars"
                    visible: range.length > 0
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: implicitWidth
                    screenName: pill.screenName
                    s: pill.s
                    gap: 5 * pill.s
                    enabled: false
                }
                Text {
                    id: statusTime
                    x: statusWss.implicitWidth + statusFace.gap
                    anchors.verticalCenter: parent.verticalCenter
                    text: clock.hhmm
                    color: Theme.cream
                    font.family: Theme.font
                    font.pixelSize: 15 * pill.s
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
                Item {
                    id: statusPair
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    readonly property real wifiW: statusWifi.visible ? statusWifi.implicitWidth : 0
                    readonly property real battW: Battery.present ? statusBatt.width : 0
                    readonly property real gapW: (wifiW > 0 && battW > 0) ? statusFace.clusterGap : 0
                    implicitWidth: wifiW + gapW + battW
                    implicitHeight: Math.max(statusWifi.implicitHeight, battW > 0 ? statusBatt.height : 0)

                    Row {
                        id: statusWifi
                        visible: pill.wifiDev !== null
                        anchors.left: parent.left
                        anchors.leftMargin: -statusFace.wifiNudge
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2 * pill.s

                        readonly property int lit: !pill.wifiOn ? 0
                            : (pill.wifiLevel > 0.66 ? 3 : (pill.wifiLevel > 0.33 ? 2 : (pill.wifiLevel > 0 ? 1 : 0)))

                        Repeater {
                            model: 3

                            delegate: Item {
                                required property int index

                                width: 2.4 * pill.s
                                height: 10 * pill.s

                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: [4, 7, 10][index] * pill.s
                                    radius: width / 2
                                    color: index < statusWifi.lit ? Theme.cream : Theme.hair
                                }
                            }
                        }
                    }

                    MiniBattery {
                        id: statusBatt

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        s: pill.s * 0.88
                        shimmerOn: !Flags.reduceMotion
                        showPercent: Flags.batteryPercent
                    }
                }
            }
        }
    }

    KbLayout {
        id: kbLayout
        active: Wm.caps.keyboardLayout
        visible: Wm.caps.keyboardLayout
    }

    Item {
        id: hover
        anchors.fill: parent
        opacity: pill.mode === "hover" && !pill.waybar ? Math.pow(pill.morphCloseness, 1.2) : 0
        visible: !pill.waybar
        Behavior on opacity { NumberAnimation { duration: pill.mode === "hover" ? Motion.pillFast : 40 } }

        readonly property bool live: pill.mode === "hover"

        Row {
            id: hoverRow
            anchors.centerIn: parent
            spacing: 20 * pill.s

            OsMark {
                id: osMark
                anchors.verticalCenter: parent.verticalCenter
                s: pill.s
                enabled: hover.live
                onActivated: pill.requestSurface("profile")
            }

            Workspaces {
                id: ws
                anchors.verticalCenter: parent.verticalCenter
                width: implicitWidth
                screenName: pill.screenName
                s: pill.s
                gap: 8 * pill.s
                enabled: hover.live
                onHoverIndexChanged: if (hoverIndex >= 0) {
                    pill.soulTarget = "ws";
                    pill.soulWsIndex = hoverIndex;
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 22 * pill.s
                color: Theme.hair
            }

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: hoverClock.implicitWidth
                height: hoverClock.implicitHeight

                Column {
                    id: hoverClock
                    anchors.centerIn: parent
                    spacing: 2 * pill.s
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: clock.hhmm
                        color: Theme.cream
                        font.family: Theme.font
                        font.pixelSize: 18 * pill.s
                        font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: clock.date
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 8.5 * pill.s
                        font.weight: Font.Medium
                        font.capitalization: Font.AllUppercase
                        font.letterSpacing: 1.6 * pill.s
                    }
                }

                MouseArea {
                    anchors.centerIn: parent
                    width: hoverClock.implicitWidth + 22 * pill.s
                    height: hoverClock.implicitHeight + 10 * pill.s
                    enabled: hover.live
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pill.requestSurface("calendar")
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 22 * pill.s
                color: Theme.hair
            }

            Row {
                id: statusRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12 * pill.s

                Item {
                    id: weatherGlance
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Weather.ready
                    width: weatherRow.implicitWidth
                    height: weatherRow.implicitHeight

                    Row {
                        id: weatherRow
                        anchors.centerIn: parent
                        spacing: 5 * pill.s

                        GlyphIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16 * pill.s
                            height: 16 * pill.s
                            name: Weather.glyphFor(Weather.codeNow, Weather.isDay)
                            color: Theme.iconDim
                            stroke: 1.8
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Weather.tempNow + "°"
                            color: Theme.iconDim
                            font.family: Theme.font
                            font.pixelSize: 12.5 * pill.s
                            font.weight: Font.Medium
                            font.features: { "tnum": 1 }
                        }
                    }

                    MouseArea {
                        id: weatherArea
                        anchors.centerIn: parent
                        width: weatherRow.implicitWidth + 12 * pill.s
                        height: weatherRow.implicitHeight + 8 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("weather")
                    }
                }

                Loader {
                    id: minimized
                    active: Wm.caps.minimizable
                    source: active ? Qt.resolvedUrl("surfaces/MinimizedTray.qml") : ""
                    anchors.verticalCenter: parent.verticalCenter
                    visible: item && item.count > 0
                    onLoaded: {
                        item.s = Qt.binding(function() { return pill.s; });
                        item.screenName = Qt.binding(function() { return pill.screenName; });
                        item.enabled = Qt.binding(function() { return hover.live; });
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Wm.caps.minimizable && minimized.item && minimized.item.count > 0
                    width: 1
                    height: 14 * pill.s
                    color: Theme.hair
                    opacity: 0.7
                }

                Tray {
                    anchors.verticalCenter: parent.verticalCenter
                    s: pill.s
                    barWindow: pill.barWindow
                    enabled: hover.live
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: pill.wifiDev !== null || pill.btAdapter !== null || Battery.present
                    spacing: 12 * pill.s

                    Item {
                        id: wifiIcon
                        anchors.verticalCenter: parent.verticalCenter
                        visible: pill.wifiDev !== null
                        width: 15 * pill.s
                        height: 15 * pill.s

                        WifiGlyph {
                            anchors.centerIn: parent
                            s: pill.s
                            level: pill.wifiLevel
                            on: pill.wifiOn
                            stroke: 1.7
                        }

                        MouseArea {
                            id: wifiArea
                            anchors.fill: parent
                            anchors.margins: -6 * pill.s
                            hoverEnabled: true
                            enabled: hover.live
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (e.button === Qt.RightButton) {
                                    if (typeof Networking !== "undefined" && Networking)
                                        Networking.wifiEnabled = !Networking.wifiEnabled;
                                    return;
                                }
                                pill.requestSurface("wifi");
                            }
                            onContainsMouseChanged: if (containsMouse) pill.soulTarget = "wifi"
                        }
                    }

                    Item {
                        id: btIcon
                        anchors.verticalCenter: parent.verticalCenter
                        visible: pill.btAdapter !== null
                        width: 15 * pill.s
                        height: 15 * pill.s

                        GlyphIcon {
                            anchors.fill: parent
                            name: "bluetooth"
                            color: btArea.containsMouse ? Theme.cream
                                : (pill.btOn ? Theme.iconDim : Qt.alpha(Theme.iconDim, 0.4))
                            stroke: 1.7
                        }

                        MouseArea {
                            id: btArea
                            anchors.fill: parent
                            anchors.margins: -6 * pill.s
                            hoverEnabled: true
                            enabled: hover.live
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (e) => {
                                if (e.button === Qt.RightButton) {
                                    if (pill.btAdapter)
                                        pill.btAdapter.enabled = !pill.btAdapter.enabled;
                                    return;
                                }
                                pill.requestSurface("bt");
                            }
                            onContainsMouseChanged: if (containsMouse) pill.soulTarget = "bt"
                        }
                    }

                    Item {
                        id: batteryIcon
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Battery.present
                        width: battPct.implicitWidth
                        height: 17 * pill.s

                        Text {
                            id: battPct
                            anchors.centerIn: parent
                            text: Battery.pct + "%"
                            color: Battery.low ? Theme.vermLit : (Battery.charging ? Theme.flameGlow : Theme.iconDim)
                            font.family: Theme.font
                            font.pixelSize: 13 * pill.s
                            font.weight: Battery.charging ? Font.DemiBold : Font.Medium
                            font.features: { "tnum": 1 }
                        }

                        MouseArea {
                            id: batteryArea
                            anchors.fill: parent
                            anchors.margins: -6 * pill.s
                            hoverEnabled: true
                            enabled: hover.live
                            cursorShape: Qt.PointingHandCursor
                            onClicked: pill.requestSurface("battery")
                            onContainsMouseChanged: if (containsMouse) pill.soulTarget = "battery"
                        }
                    }
                }

                Item {
                    id: inboxIcon
                    anchors.verticalCenter: parent.verticalCenter
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: Flags.dnd ? "dnd" : "inbox"
                        color: inboxArea.containsMouse ? Theme.cream
                            : (Flags.dnd ? Theme.vermLit : Theme.iconDim)
                        stroke: 1.7
                    }

                    Rectangle {
                        visible: Notifs.unread > 0
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: -2 * pill.s
                        anchors.rightMargin: -2 * pill.s
                        width: 5 * pill.s
                        height: 5 * pill.s
                        radius: width / 2
                        color: Theme.flameGlow
                    }

                    MouseArea {
                        id: inboxArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("link")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "inbox"
                    }
                }

                Item {
                    id: mixerIcon
                    anchors.verticalCenter: parent.verticalCenter
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "mixer"
                        color: mixerArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: mixerArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("mixer")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "mixer"
                    }
                }

                Item {
                    id: sysmonIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowSysmon
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "monitor"
                        color: sysmonArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: sysmonArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("sysmon")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "sysmon"
                    }
                }

                Item {
                    id: aiIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowAi && AiUsage.hasProviders
                    width: 30 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 17 * pill.s
                        height: width
                        name: "robot"
                        color: aiArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    Rectangle {
                        visible: AiUsage.topLimit >= 0
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: -2 * pill.s
                        width: Math.max(12 * pill.s, aiBadge.implicitWidth + 4 * pill.s)
                        height: 10 * pill.s
                        radius: 3 * pill.s
                        color: Theme.frameBg
                        border.width: 1
                        border.color: AiUsage.topLimit >= 0.9 ? Theme.verm
                            : (AiUsage.topLimit >= 0.7 ? Theme.flameGlow : Theme.hair)

                        Text {
                            id: aiBadge
                            anchors.centerIn: parent
                            text: Math.round(Math.max(0, AiUsage.topLimit) * 100)
                            color: AiUsage.topLimit >= 0.9 ? Theme.verm
                                : (AiUsage.topLimit >= 0.7 ? Theme.flameGlow : Theme.vermLit)
                            font.family: Theme.font
                            font.pixelSize: 6.5 * pill.s
                            font.weight: Font.Bold
                            font.features: { "tnum": 1 }
                        }
                    }

                    MouseArea {
                        id: aiArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("aiUsage")
                    }
                }

                Item {
                    id: recorderIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowRecorder || ScreenRec.recording
                    width: ScreenRec.recording ? Math.max(17 * pill.s, hoverRec.contentWidth) : 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        visible: !ScreenRec.recording
                        name: "video"
                        color: recorderArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    RecBadge {
                        id: hoverRec
                        anchors.centerIn: parent
                        s: pill.s
                        dotSize: 10 * pill.s
                        spacing: 5 * pill.s
                    }

                    MouseArea {
                        id: recorderArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: (e) => {
                            if (e.button === Qt.RightButton) {
                                if (ScreenRec.recording)
                                    ScreenRec.stop();
                                return;
                            }
                            pill.requestSurface("recorder");
                        }
                        onDoubleClicked: (e) => {
                            if (e.button === Qt.LeftButton && ScreenRec.recording)
                                ScreenRec.stop();
                        }
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "recorder"
                    }
                }

                Item {
                    id: timerIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowTimer
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "stopwatch"
                        color: timerArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: timerArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("timer")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "timer"
                    }
                }

                Item {
                    id: wallpaperIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowWallpaper
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "wallpaper"
                        color: wallpaperArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: wallpaperArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("wallpaper")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "wallpaper"
                    }
                }

                Item {
                    id: fileTrayIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowFileTray
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "folder"
                        color: fileTrayArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: fileTrayArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("filetray")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "filetray"
                    }
                }

                Item {
                    id: clipboardIcon
                    anchors.verticalCenter: parent.verticalCenter
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "clipboard"
                        color: clipboardArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: clipboardArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("clipboard")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "clipboard"
                    }
                }

                Item {
                    id: emojiIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowEmoji
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "emoji"
                        color: emojiArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: emojiArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("emoji")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "emoji"
                    }
                }

                Item {
                    id: scratchIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowScratch
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "type"
                        color: scratchArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: scratchArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("scratch")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "scratch"
                    }
                }

                Item {
                    id: launcherIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowLauncher
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "app-window"
                        color: launcherArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: launcherArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("launcher")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "launcher"
                    }
                }

                Item {
                    id: appearanceIcon
                    anchors.verticalCenter: parent.verticalCenter
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "cog"
                        scale: 0.86
                        transformOrigin: Item.Center
                        color: appearanceArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.6
                    }

                    MouseArea {
                        id: appearanceArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("appearance")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "appearance"
                    }
                }

                Item {
                    id: powerIcon
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.pillShowPower
                    width: 17 * pill.s
                    height: 17 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "shutdown"
                        color: powerArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    MouseArea {
                        id: powerArea
                        anchors.fill: parent
                        anchors.margins: -6 * pill.s
                        hoverEnabled: true
                        enabled: hover.live
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.requestSurface("power")
                        onContainsMouseChanged: if (containsMouse) pill.soulTarget = "power"
                    }
                }
            }
        }
    }

    Item {
        id: waybarDrawer
        readonly property bool open: pill.waybarDrawer
        readonly property var shortcuts: [
            { name: "calendar", glyph: "clock", label: "Calendar", on: true },
            { name: "weather", glyph: Weather.ready ? Weather.glyphFor(Weather.codeNow, Weather.isDay) : "sun", label: "Weather", on: Weather.ready },
            { name: "link", glyph: "inbox", label: "Inbox", on: true },
            { name: "launcher", glyph: "app-window", label: "Apps", on: Flags.pillShowLauncher },
            { name: "clipboard", glyph: "clipboard", label: "Clip", on: true },
            { name: "mixer", glyph: "mixer", label: "Mixer", on: true },
            { name: "filetray", glyph: "folder", label: "Files", on: Flags.pillShowFileTray },
            { name: "emoji", glyph: "emoji", label: "Emoji", on: Flags.pillShowEmoji },
            { name: "scratch", glyph: "type", label: "Scratch", on: Flags.pillShowScratch },
            { name: "wallpaper", glyph: "wallpaper", label: "Wall", on: Flags.pillShowWallpaper },
            { name: "sysmon", glyph: "monitor", label: "System", on: Flags.pillShowSysmon },
            { name: "aiUsage", glyph: "robot", label: "AI", on: Flags.pillShowAi },
            { name: "recorder", glyph: "video", label: "Record", on: Flags.pillShowRecorder },
            { name: "timer", glyph: "stopwatch", label: "Timer", on: Flags.pillShowTimer },
            { name: "appearance", glyph: "cog", label: "Settings", on: true },
            { name: "power", glyph: "shutdown", label: "Power", on: Flags.pillShowPower }
        ]

        x: pill.waybarDrawerX
        y: pill.waybarDrawerY
        width: pill.waybarDrawerW
        height: pill.waybarDrawerH
        visible: opacity > 0.01
        opacity: open ? 1 : 0
        enabled: open
        transform: Translate {
            x: waybarDrawer.open ? 0 : 18 * pill.s
            Behavior on x { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase } }
        }
        Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase } }

        WaybarPanel {
            anchors.fill: parent
            radius: 16 * pill.s
            color: pill.waybarPanel
            edgeColor: pill.waybarBorder
            veilAlpha: pill.waybarVeil
            shadowed: true
            shadowBlur: 0.85
            shadowVertical: 8 * pill.s
            shadowOpacity: pill.waybarShadowOpacity
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        Column {
            id: drawerBody
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14 * pill.s
            spacing: 10 * pill.s

            Item {
                width: parent.width
                height: 40 * pill.s

                Column {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2 * pill.s
                    Text {
                        text: clock.hhmm
                        color: Theme.cream
                        font.family: Theme.font
                        font.pixelSize: 22 * pill.s
                        font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        text: clock.date
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 9 * pill.s
                        font.weight: Font.Medium
                        font.capitalization: Font.AllUppercase
                        font.letterSpacing: 1.4 * pill.s
                    }
                }

                Item {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    width: 18 * pill.s
                    height: 18 * pill.s

                    GlyphIcon {
                        anchors.fill: parent
                        name: "close"
                        color: drawerCloseArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }
                    MouseArea {
                        id: drawerCloseArea
                        anchors.fill: parent
                        anchors.margins: -5 * pill.s
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pill.closeWaybarDrawer()
                    }
                }
            }

            Text {
                text: "WORKSPACES"
                color: Theme.dim
                font.family: Theme.fontMono
                font.pixelSize: 8 * pill.s
                font.letterSpacing: 1.3 * pill.s
            }
            Workspaces {
                s: pill.s
                screenName: pill.screenName
                gap: 6 * pill.s
                enabled: waybarDrawer.open
            }

            Item {
                visible: Flags.waybarShowLoad
                width: parent.width
                height: drawerLoad.implicitHeight

                Row {
                    id: drawerLoad
                    spacing: 10 * pill.s
                    Text {
                        text: "CPU " + Sysmon.cpu + "%"
                        color: Theme.iconDim
                        font.family: Theme.fontMono
                        font.pixelSize: 10.5 * pill.s
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        text: "RAM " + Sysmon.memUsedGb.toFixed(1) + "G"
                        color: Theme.iconDim
                        font.family: Theme.fontMono
                        font.pixelSize: 10.5 * pill.s
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        visible: Sysmon.cpuTemp >= 0
                        text: Sysmon.cpuTemp + "°C"
                        color: Sysmon.cpuTemp >= 85 ? Theme.vermLit : Theme.iconDim
                        font.family: Theme.fontMono
                        font.pixelSize: 10.5 * pill.s
                        font.features: { "tnum": 1 }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pill.requestWaybarSurface("sysmon", null, "center")
                }
            }

            Text {
                text: "TOGGLES"
                color: Theme.dim
                font.family: Theme.fontMono
                font.pixelSize: 8 * pill.s
                font.letterSpacing: 1.3 * pill.s
            }
            Flow {
                width: parent.width
                spacing: 6 * pill.s

                Repeater {
                    model: [
                        { key: "wifi", glyph: "wifi", label: "Wi-Fi", on: pill.wifiOn },
                        { key: "bt", glyph: "bluetooth", label: "Bluetooth", on: pill.btOn },
                        { key: "dnd", glyph: "dnd", label: "DND", on: Flags.dnd },
                        { key: "awake", glyph: "awake", label: "Awake", on: Flags.keepAwake }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        width: (parent.width - 6 * pill.s) / 2
                        height: 30 * pill.s
                        radius: 9 * pill.s
                        color: modelData.on
                            ? Qt.alpha(Theme.vermLit, toggleArea.containsMouse ? 0.26 : 0.16)
                            : (toggleArea.containsMouse ? Qt.alpha(Theme.cream, 0.12) : pill.waybarChipBg)

                        Row {
                            anchors.centerIn: parent
                            spacing: 6 * pill.s
                            GlyphIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 13 * pill.s
                                height: 13 * pill.s
                                name: modelData.glyph
                                color: modelData.on ? Theme.vermLit : Theme.iconDim
                                stroke: 1.7
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                                color: modelData.on ? Theme.cream : Theme.iconDim
                                font.family: Theme.font
                                font.pixelSize: 10 * pill.s
                            }
                        }

                        MouseArea {
                            id: toggleArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData.key === "wifi")
                                    pill.requestWaybarSurface("wifi", null, "center");
                                else if (modelData.key === "bt")
                                    pill.requestWaybarSurface("bt", null, "center");
                                else if (modelData.key === "dnd")
                                    Flags.dnd = !Flags.dnd;
                                else if (modelData.key === "awake")
                                    Flags.keepAwake = !Flags.keepAwake;
                            }
                        }
                    }
                }
            }

            Text {
                text: "SURFACES"
                color: Theme.dim
                font.family: Theme.fontMono
                font.pixelSize: 8 * pill.s
                font.letterSpacing: 1.3 * pill.s
            }
            Flow {
                width: parent.width
                spacing: 6 * pill.s

                Repeater {
                    model: waybarDrawer.shortcuts

                    delegate: Rectangle {
                        required property var modelData

                        visible: modelData.on
                        width: (parent.width - 18 * pill.s) / 4
                        height: 50 * pill.s
                        radius: 10 * pill.s
                        color: tileArea.containsMouse ? Qt.alpha(Theme.cream, 0.12) : "transparent"

                        Column {
                            anchors.centerIn: parent
                            spacing: 4 * pill.s
                            GlyphIcon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 17 * pill.s
                                height: 17 * pill.s
                                name: modelData.glyph
                                color: tileArea.containsMouse ? Theme.cream : Theme.iconDim
                                stroke: 1.7
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.label
                                color: tileArea.containsMouse ? Theme.cream : Theme.dim
                                font.family: Theme.font
                                font.pixelSize: 8.5 * pill.s
                            }
                        }

                        MouseArea {
                            id: tileArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: pill.requestWaybarSurface(modelData.name, null, "center")
                        }
                    }
                }
            }
        }
    }

    Item {
        id: surfaceHost
        readonly property bool floatCard: pill.launcherFloating
        readonly property bool waybarPopup: pill.waybar && pill.waybarPopupName
        x: floatCard ? pill.launcherCardX - pill.x
            : (waybarPopup ? pill.waybarPopupX : 0)
        y: floatCard ? pill.launcherCardY - pill.y
            : (waybarPopup ? pill.waybarPopupY : 0)
        width: floatCard ? pill.launcherCardW
            : (waybarPopup ? pill.waybarPopupW : pill.width)
        height: floatCard ? pill.launcherCardH
            : (waybarPopup ? pill.waybarPopupH : pill.height)

        opacity: pill.waybar ? (pill.surfaceOpen ? 1 : 0) : 1
        Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase } }
        transformOrigin: Item.Top
        scale: pill.waybar ? (pill.surfaceOpen ? 1 : 0.97) : 1
        Behavior on scale { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase } }
        transform: Translate {
            y: pill.waybar ? (pill.surfaceOpen ? 0 : -10 * pill.s) : 0
            Behavior on y { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase } }
        }

        WaybarPanel {
            id: surfaceBg
            anchors.fill: parent
            visible: pill.waybar || pill.launcherFloating || opacity > 0.01
            opacity: pill.waybar
                ? 1
                : (pill.launcherFloating ? (pill.launcherFloatClosing ? 0 : 1) : 0)
            Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase } }
            radius: pill.launcherFloating ? 22 * pill.s : 16 * pill.s
            color: pill.waybarPanel
            edgeColor: pill.waybarBorder
            veilAlpha: pill.waybarVeil
            shadowed: (pill.waybar && pill.surfaceOpen) || (pill.launcherFloating && !pill.launcherFloatClosing)
            shadowBlur: 0.85
            shadowVertical: pill.launcherFloating ? 10 * pill.s : 8 * pill.s
            shadowOpacity: pill.waybarShadowOpacity
        }
    }

    Loader {
        id: ldMixer
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Mixer {
            s: pill.s
            open: pill.mixerOpen
            morphCloseness: pill.morphCloseness
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldSound
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: SoundSurface {
            s: pill.s
            open: pill.soundOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldCalendar
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Calendar {
            s: pill.s
            open: pill.calendarOpen
            morphCloseness: pill.morphCloseness
        }
    }

    Loader {
        id: ldWeather
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: WeatherSurface {
            s: pill.s
            open: pill.weatherOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldLauncher
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Launcher {
            s: pill.s
            open: pill.launcherOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldClip
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Clipboard {
            s: pill.s
            open: pill.clipboardOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldFileTray
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: FileTraySurface {
            s: pill.s
            open: pill.fileTrayOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldEmoji
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Emoji {
            s: pill.s
            open: pill.emojiOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldScratch
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Scratchpad {
            s: pill.s
            open: pill.scratchOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldWall
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Wallpaper {
            s: pill.s
            open: pill.wallpaperOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldPower
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Power {
            s: pill.s
            open: pill.powerOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldMedia
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
sourceComponent: Media {
            s: pill.s
            open: pill.mediaOpen
            morphCloseness: pill.morphCloseness
            topFlat: (pill.mode === "game" || pill.stripBar || pill.waybar) ? 1 : 0
            pinned: pill.pinned
            onRequestClose: pill.requestClose()
            onRequestExpand: {
                pill.requestClose();
                pill.hoverLatch = true;
                pill.expandLatch = true;
            }
        }
    }

    Loader {
        id: ldTimer
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: TimerSurface {
            s: pill.s
            open: pill.timerOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldUtilities
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Utilities {
            s: pill.s
            screenName: pill.screenName
            open: pill.utilitiesOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldSystemTools
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: SystemTools {
            s: pill.s * pill.settingsScale
            open: pill.systemtoolsOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldKeybinds
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Keybinds {
            s: pill.s
            screenName: pill.screenName
            open: pill.keybindsOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldLink
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Link {
            s: pill.s
            open: pill.linkOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldWifi
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: WifiSurface {
            s: pill.s
            screenName: pill.screenName
            open: pill.wifiOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldBt
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: BtSurface {
            s: pill.s
            open: pill.btOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldBattery
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: BatterySurface {
            s: pill.s
            open: pill.batteryOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldRecorder
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Recorder {
            s: pill.s
            screenName: pill.screenName
            open: pill.recorderOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldSysmon
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: SysmonSurface {
            s: pill.s
            open: pill.sysmonOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldAiUsage
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: AiUsageSurface {
            s: pill.s
            open: pill.aiUsageOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
        }
    }

    Loader {
        id: ldAppearance
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Appearance {
            s: pill.s * pill.settingsScale
            open: pill.appearanceOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldAppcat
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: AppearanceSub {
            s: pill.s * pill.settingsScale
            open: pill.appcatOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldDisplay
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: DisplaySurface {
            s: pill.s * pill.settingsScale
            open: pill.displayOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldModules
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: ModulesSurface {
            s: pill.s * pill.settingsScale
            open: pill.modulesOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldWaybarModules
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: WaybarModulesSurface {
            s: pill.s * pill.settingsScale
            open: pill.waybarModulesOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldTheme
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: ThemeSurface {
            s: pill.s * pill.settingsScale
            open: pill.themeOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldAccent
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: AccentSurface {
            s: pill.s * pill.settingsScale
            open: pill.accentOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldGlass
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: GlassSurface {
            s: pill.s * pill.settingsScale
            open: pill.glassOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldTypography
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Typography {
            s: pill.s * pill.settingsScale
            open: pill.typographyOpen || pill.fontpickerOpen || pill.fontColorOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldInterface
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: InterfaceSurface {
            s: pill.s * pill.settingsScale
            open: pill.interfaceOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldRightClick
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: RightClickSurface {
            s: pill.s * pill.settingsScale
            open: pill.rightClickOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldWallpaperSettings
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: WallpaperSettings {
            s: pill.s * pill.settingsScale
            open: pill.wallpaperSettingsOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldStyles
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: SurfaceStyles {
            s: pill.s * pill.settingsScale
            open: pill.surfacestylesOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldProfile
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: Profile {
            s: pill.s * pill.settingsScale
            open: pill.profileOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldUpdate
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: UpdateSurface {
            s: pill.s * pill.settingsScale
            open: pill.updateOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Loader {
        id: ldLock
        parent: surfaceHost
        active: false
        anchors.fill: parent
        opacity: (pill.waybar && pill.surface.length > 0 && item && !item.open) ? 0 : 1
        sourceComponent: LockSettings {
            s: pill.s * pill.settingsScale
            open: pill.lockSettingsOpen
            morphCloseness: pill.morphCloseness
            onRequestClose: pill.requestClose()
            onRequestSurface: (name) => pill.requestSurface(name)
        }
    }

    Osd {
        id: osd
        s: pill.s
        screenName: pill.screenName
        suppressed: pill.surfaceOpen || pill.held
        recordFeedback: false
        expanded: pill.expanded
        workspaceFlash: !pill.waybar || pill.hidden
        visible: false
        enabled: false
    }

    Item {
        id: toastHost
        readonly property bool shown: pill.toastShown

        visible: pill.waybar ? opacity > 0.01 : shown
        opacity: pill.waybar ? (shown ? 1 : 0) : 1
        x: pill.toastX
        y: pill.toastY
        width: pill.toastCardW
        height: pill.toastCardH

        Behavior on opacity { NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase } }

        Behavior on y {
            NumberAnimation {
                duration: Motion.pillMorph
                easing.type: Motion.pillEase
                easing.bezierCurve: Motion.morphCurve
            }
        }

        WaybarPanel {
            anchors.fill: parent
            visible: pill.waybar
            radius: 16 * pill.s
            color: pill.waybarPanel
            edgeColor: pill.waybarBorder
            veilAlpha: pill.waybarVeil
            shadowed: true
            shadowBlur: 0.85
            shadowVertical: 6 * pill.s
            shadowOpacity: pill.waybarShadowOpacity
        }
    }

    Loader {
        id: toastLoader
        parent: toastHost
        active: pill.toastActive
        anchors.fill: parent
        anchors.topMargin: 12 * pill.s
        anchors.leftMargin: 16 * pill.s
        anchors.rightMargin: 16 * pill.s
        anchors.bottomMargin: 12 * pill.s
        enabled: pill.toastShown
        opacity: pill.toastShown ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity {
            NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.cardEase }
        }

        sourceComponent: Item {
            implicitHeight: toastContent.implicitHeight

            Toast {
                id: toastContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                s: pill.s
                live: pill.toastShown
                notif: Notifs.shownPopup
            }

            Text {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.rightMargin: 22 * pill.s
                visible: Notifs.popups.length > 1
                text: "+" + (Notifs.popups.length - 1)
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 9 * pill.s
                font.weight: Font.DemiBold
            }
        }
    }

    Item {
        id: quickChooser
        anchors.fill: parent
        anchors.margins: 6 * pill.s
        enabled: pill.mode === "quickChoose"
        opacity: pill.mode === "quickChoose" ? Math.pow(pill.morphCloseness, 1.3) : 0
        visible: opacity > 0.01
        Behavior on opacity {
            NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard }
        }

        Row {
            id: quickSources
            anchors.fill: parent
            visible: !ScreenRec.quickScreenChoosing
            spacing: 6 * pill.s

            Repeater {
                model: [
                    { kind: "screen", label: "Screen", glyph: "monitor" },
                    { kind: "window", label: "Window / Region", glyph: "video" }
                ]

                Rectangle {
                    id: qSrcTile
                    required property int index
                    required property var modelData
                    readonly property bool selected: pill.quickChoosing && !ScreenRec.quickScreenChoosing
                        && pill.quickIndex === qSrcTile.index
                    width: (quickSources.width - 6 * pill.s) / 2
                    height: parent.height
                    radius: 11 * pill.s
                    color: (qSrcArea.containsMouse || selected) ? Qt.alpha(Theme.vermLit, 0.16) : Theme.tileBg
                    border.width: 1
                    border.color: (qSrcArea.containsMouse || selected)
                        ? Qt.alpha(Theme.vermLit, selected ? 0.85 : 0.5) : Theme.border
                    Behavior on color { ColorAnimation { duration: Motion.pillFast } }

                    Row {
                        anchors.centerIn: parent
                        spacing: 8 * pill.s

                        GlyphIcon {
                            width: 16 * pill.s
                            height: 16 * pill.s
                            name: qSrcTile.modelData.glyph
                            color: (qSrcArea.containsMouse || qSrcTile.selected) ? Theme.vermLit : Theme.iconDim
                            stroke: 1.7
                        }
                        Text {
                            height: 16 * pill.s
                            verticalAlignment: Text.AlignVCenter
                            text: qSrcTile.modelData.label
                            color: (qSrcArea.containsMouse || qSrcTile.selected) ? Theme.cream : Theme.subtle
                            font.family: Theme.font
                            font.pixelSize: 11 * pill.s
                            font.weight: Font.Bold
                        }
                    }

                    MouseArea {
                        id: qSrcArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onContainsMouseChanged: if (containsMouse) pill.quickIndex = qSrcTile.index
                        onClicked: pill.quickChooseSource(qSrcTile.modelData.kind)
                    }
                }
            }
        }

        ListView {
            id: quickScreens
            anchors.fill: parent
            anchors.rightMargin: 22 * pill.s
            visible: ScreenRec.quickScreenChoosing
            orientation: ListView.Horizontal
            spacing: 6 * pill.s
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: ScreenRec.monitors

            delegate: Rectangle {
                id: qMonTile
                required property int index
                required property var modelData
                readonly property bool selected: ScreenRec.quickScreenChoosing
                    && pill.quickScreenIndex === qMonTile.index
                width: 152 * pill.s
                height: quickScreens.height
                radius: 11 * pill.s
                color: (qMonArea.containsMouse || selected) ? Qt.alpha(Theme.vermLit, 0.16) : Theme.tileBg
                border.width: 1
                border.color: (qMonArea.containsMouse || selected)
                    ? Qt.alpha(Theme.vermLit, selected ? 0.85 : 0.5) : Theme.border
                Behavior on color { ColorAnimation { duration: Motion.pillFast } }

                Column {
                    anchors.centerIn: parent
                    spacing: 2 * pill.s

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qMonTile.modelData.name
                        color: Theme.cream
                        font.family: Theme.font
                        font.pixelSize: 11.5 * pill.s
                        font.weight: Font.Bold
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qMonTile.modelData.w + " × " + qMonTile.modelData.h
                        color: Theme.subtle
                        font.family: Theme.font
                        font.pixelSize: 9.5 * pill.s
                        font.features: { "tnum": 1 }
                    }
                }

                MouseArea {
                    id: qMonArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onContainsMouseChanged: if (containsMouse)
                        pill.quickScreenIndex = qMonTile.index
                    onClicked: pill.quickPickMonitor(qMonTile.modelData.name)
                }
            }
        }

        WheelScroller {
            flick: quickScreens
            s: pill.s
            anchors.fill: quickScreens
            visible: ScreenRec.quickScreenChoosing
        }

        GlyphIcon {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 5 * pill.s
            visible: ScreenRec.quickScreenChoosing
            width: 12 * pill.s
            height: 12 * pill.s
            name: "chevron-left"
            color: qBackArea.containsMouse ? Theme.cream : Theme.faint
            stroke: 2

            MouseArea {
                id: qBackArea
                anchors.fill: parent
                anchors.margins: -7 * pill.s
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ScreenRec.quickScreenChoosing = false
            }
        }
    }

    Item {
        id: quickCount
        anchors.fill: parent
        enabled: pill.mode === "quickCount"
        opacity: pill.mode === "quickCount" ? Math.pow(pill.morphCloseness, 1.3) : 0
        visible: opacity > 0.01
        Behavior on opacity {
            NumberAnimation { duration: Motion.pillStandard; easing.type: Motion.easeStandard }
        }

        Column {
            anchors.centerIn: parent
            spacing: 1 * pill.s

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: ScreenRec.countdown
                color: Theme.flameGlow
                font.family: Theme.font
                font.pixelSize: 28 * pill.s
                font.weight: Font.ExtraBold
                font.features: { "tnum": 1 }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "GET READY"
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 8.5 * pill.s
                font.weight: Font.Bold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1.6 * pill.s
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: ScreenRec.cancel()
        }
    }

}
