import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    property alias dnd: adapter.dnd
    property alias keepAwake: adapter.keepAwake
    property alias time12h: adapter.time12h
    property alias clockSeconds: adapter.clockSeconds
    property alias mainDisplay: adapter.mainDisplay
    //* Status face: draw the charge number inside the battery. Off leaves the fill and charging bolt.
    property alias batteryPercent: adapter.batteryPercent
    property alias expandTo: adapter.expandTo
    property alias clockIcon: adapter.clockIcon
    property alias paletteMode: adapter.paletteMode
    property alias wallpaperDir: adapter.wallpaperDir
    property alias wallpaperFit: adapter.wallpaperFit
    property alias wallpaperFps: adapter.wallpaperFps
    property alias wallpaperTransition: adapter.wallpaperTransition
    property alias uiScale: adapter.uiScale
    property alias dockUiScale: adapter.dockUiScale
    property alias reduceMotion: adapter.reduceMotion
    //* Workspace-switch OSD: "auto" hides the capsule while the Status pill face already shows the bars, "always" shows it on every switch, "off" never shows it.
    property alias workspaceOsd: adapter.workspaceOsd
    //* Where the OSD capsule appears: "top", "bottom", "topRight" or "bottomRight".
    property alias osdPosition: adapter.osdPosition
    property alias manualHue: adapter.manualHue
    property alias manualDark: adapter.manualDark
    property alias manualSat: adapter.manualSat
    property alias dockManualHue: adapter.dockManualHue
    property alias dockManualSat: adapter.dockManualSat
    property alias dockManualDark: adapter.dockManualDark
    property alias accentOverride: adapter.accentOverride
    property alias textOverride: adapter.textOverride
    property alias uiFont: adapter.uiFont
    property alias pillOpacity: adapter.pillOpacity
    property alias glass: adapter.glass
    property alias glassText: adapter.glassText
    property alias motionStyle: adapter.motionStyle
    property alias autoHide: adapter.autoHide
    property alias dockEnabled: adapter.dockEnabled
    property alias dockAutoHide: adapter.dockAutoHide
    property alias dockTheme: adapter.dockTheme
    property alias dockStyle: adapter.dockStyle
    property alias dockMotionStyle: adapter.dockMotionStyle
    property alias dockMinimal: adapter.dockMinimal
    property alias topGap: adapter.topGap
    property alias appGap: adapter.appGap
    property alias dockGap: adapter.dockGap
    property alias oled: adapter.oled
    property alias dockOled: adapter.dockOled
    property alias recordCountdown: adapter.recordCountdown
    //* Recording status indicator: "timer" = pulsing dot + elapsed time, "dot" = dot only.
    property alias recordStatus: adapter.recordStatus
    property alias recordDir: adapter.recordDir
    property alias shotDir: adapter.shotDir
    property alias recordFps: adapter.recordFps
    property alias recordQuality: adapter.recordQuality
    property alias recordCursor: adapter.recordCursor
    property alias recordMic: adapter.recordMic
    property alias recordDesktop: adapter.recordDesktop
    property alias recordClearedBefore: adapter.recordClearedBefore
    property alias weatherCity: adapter.weatherCity
    property alias musicViz: adapter.musicViz
    property alias gameMode: adapter.gameMode
    property alias gamePrevDnd: adapter.gamePrevDnd
    property alias gamePrevViz: adapter.gamePrevViz
    property alias gamePrevAwake: adapter.gamePrevAwake
    property alias gamePrevProfile: adapter.gamePrevProfile
    property alias nightLightMode: adapter.nightLightMode
    property alias nightLightTemp: adapter.nightLightTemp
    property alias nightLightOnMin: adapter.nightLightOnMin
    property alias nightLightOffMin: adapter.nightLightOffMin
    property alias memorySaver: adapter.memorySaver
    property alias unloadSec: adapter.unloadSec
    property alias styleMedia: adapter.styleMedia
    property alias styleMixer: adapter.styleMixer
    property alias styleSysmon: adapter.styleSysmon
    property alias styleScratch: adapter.styleScratch
    property alias styleLock: adapter.styleLock
    property alias styleWaybar: adapter.styleWaybar
    //* Waybar bar height: "compact" (34), "standard" (38) or "tall" (44).
    property alias waybarHeight: adapter.waybarHeight
    //* Waybar module spacing: "tight", "regular" or "roomy".
    property alias waybarDensity: adapter.waybarDensity
    //* Subtle theme-aware backdrop behind the Minimal waybar style.
    property alias waybarScrim: adapter.waybarScrim
    //* Launcher face: "default", "tiles", "rail", "spotlight" or "console".
    property alias styleLauncher: adapter.styleLauncher
    //* Where the launcher opens: "auto" morphs in place, otherwise top/center/bottom anchors.
    property alias launcherPosition: adapter.launcherPosition
    //* Where the dock Apps panel opens: "center", "aboveDock", "topLeft", "topRight", "bottomLeft" or "bottomRight".
    property alias dockLauncherPosition: adapter.dockLauncherPosition

    property alias cycleSlot4: adapter.cycleSlot4
    property alias cycleSlot5: adapter.cycleSlot5

    property alias pillShowSysmon: adapter.pillShowSysmon
    property alias pillShowRecorder: adapter.pillShowRecorder
    property alias pillShowWallpaper: adapter.pillShowWallpaper
    property alias pillShowScratch: adapter.pillShowScratch
    property alias pillShowLauncher: adapter.pillShowLauncher
    property alias pillShowEmoji: adapter.pillShowEmoji
    property alias pillShowPower: adapter.pillShowPower
    property alias pillShowTimer: adapter.pillShowTimer
    //* Hover-row AI usage chip: plan limits and local token totals for the agents in use.
    property alias pillShowAi: adapter.pillShowAi
    property alias pillShowFileTray: adapter.pillShowFileTray
    //* Waybar module toggles. Workspaces, clock, recording chip and drawer chevron stay visible.
    property alias waybarShowLoad: adapter.waybarShowLoad
    property alias waybarShowAudio: adapter.waybarShowAudio
    property alias waybarShowBattery: adapter.waybarShowBattery
    property alias waybarShowWifi: adapter.waybarShowWifi
    property alias waybarShowBluetooth: adapter.waybarShowBluetooth
    property alias waybarShowInbox: adapter.waybarShowInbox
    property alias waybarShowAwake: adapter.waybarShowAwake
    property alias waybarShowMedia: adapter.waybarShowMedia
    property alias waybarShowWeather: adapter.waybarShowWeather
    property alias waybarShowTray: adapter.waybarShowTray
    property alias waybarShowLayout: adapter.waybarShowLayout
    property alias waybarShowBrightness: adapter.waybarShowBrightness
    property alias waybarLeftLoad: adapter.waybarLeftLoad
    property alias waybarLeftAudio: adapter.waybarLeftAudio
    property alias waybarLeftBattery: adapter.waybarLeftBattery
    property alias waybarLeftWifi: adapter.waybarLeftWifi
    property alias waybarLeftBluetooth: adapter.waybarLeftBluetooth
    property alias waybarLeftInbox: adapter.waybarLeftInbox
    property alias waybarLeftAwake: adapter.waybarLeftAwake
    property alias waybarLeftMedia: adapter.waybarLeftMedia
    property alias waybarLeftWeather: adapter.waybarLeftWeather
    property alias waybarLeftTray: adapter.waybarLeftTray
    property alias waybarLeftLayout: adapter.waybarLeftLayout
    property alias waybarLeftBrightness: adapter.waybarLeftBrightness
    property alias waybarFaceWeather: adapter.waybarFaceWeather
    property alias waybarFaceBrightness: adapter.waybarFaceBrightness
    property alias waybarFaceAudio: adapter.waybarFaceAudio
    property alias waybarFaceBattery: adapter.waybarFaceBattery
    property alias waybarFaceWifi: adapter.waybarFaceWifi
    property alias waybarFaceMedia: adapter.waybarFaceMedia
    property alias waybarModuleOrder: adapter.waybarModuleOrder
    property alias waybarEditMode: adapter.waybarEditMode
    property alias lyricsInMedia: adapter.lyricsInMedia
    property alias desktopWidgets: adapter.desktopWidgets
    property alias desktopLayout: adapter.desktopLayout

        property alias lockShowAvatar: adapter.lockShowAvatar
        property alias lockShowWifi: adapter.lockShowWifi
        property alias lockShowBattery: adapter.lockShowBattery

        property alias lockBlur: adapter.lockBlur
        property alias lockBackground: adapter.lockBackground
        property alias lockMethod: adapter.lockMethod
        property alias lockAvatarPath: adapter.lockAvatarPath
        property alias lockShowMedia: adapter.lockShowMedia

    FileView {
        id: file

        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/atoll/flags.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: function(error) {
            if (error === FileViewError.FileNotFound)
                writeAdapter();

        }

        JsonAdapter {
            id: adapter

            property bool dnd: false
            property bool keepAwake: false
            property bool time12h: false
            property bool clockSeconds: false
            property string mainDisplay: "minimal"
            //* Status face: draw the charge number inside the battery. Off leaves the fill and charging bolt.
            property bool batteryPercent: true
            //* What the media card's Expand control and a pill click open: "media" opens the media surface, "pill" swaps to the expanded pill with media controls.
            property string expandTo: "pill"
            property bool clockIcon: true
            property string paletteMode: "static"
            property string wallpaperDir: ""
            property string wallpaperFit: "crop"
            property int wallpaperFps: 60
            property string wallpaperTransition: "wave"
            property real uiScale: 1
            property real dockUiScale: 1
            property bool reduceMotion: false
            //* Workspace-switch OSD: "auto" hides the capsule while the Status pill face already shows the bars, "always" shows it on every switch, "off" never shows it.
            property string workspaceOsd: "auto"
            property string osdPosition: "top"
            property int manualHue: 30
            property bool manualDark: true
            property real manualSat: 0.5
            property int dockManualHue: 30
            property bool dockManualDark: true
            property real dockManualSat: 0.5
            property string accentOverride: ""
            property string textOverride: ""
            property string uiFont: ""
            property real pillOpacity: 1
            property bool glass: true
            property real glassText: 0
            property string motionStyle: "standard"
            property bool autoHide: true
            property bool dockEnabled: true
            property bool dockAutoHide: true
            property string dockTheme: "dark"
            property string dockStyle: "transparent"
            property string dockMotionStyle: "standard"
            property bool dockMinimal: false
            property real topGap: 1
            property real appGap: 1
            property real dockGap: 1
            property bool oled: false
            property bool dockOled: false
            property int recordCountdown: 5
            property string recordStatus: "timer"
            property string recordDir: ""
            property string shotDir: ""
            property int recordFps: 60
            property string recordQuality: "high"
            property bool recordCursor: true
            property bool recordMic: true
            property bool recordDesktop: true
            property real recordClearedBefore: 0
            property string weatherCity: ""
            property bool musicViz: true
            property bool gameMode: false
            property bool gamePrevDnd: false
            property bool gamePrevViz: true
            property bool gamePrevAwake: false
            property string gamePrevProfile: ""
            property string nightLightMode: "off"
            property int nightLightTemp: 4000
            property int nightLightOnMin: 1260
            property int nightLightOffMin: 450
            property string styleMedia: "default"
            property string styleMixer: "default"
            property string styleSysmon: "default"
            property string styleScratch: "default"
            property string styleLock: "default"
            property string styleWaybar: "flat"
            property string waybarHeight: "standard"
            property string waybarDensity: "regular"
            property bool waybarScrim: true
            property string styleLauncher: "default"
            property string launcherPosition: "auto"
            property string dockLauncherPosition: "center"
            property bool memorySaver: true
            property real unloadSec: 30
            property string cycleSlot4: ""
            property string cycleSlot5: ""
            property bool pillShowSysmon: true
            property bool pillShowRecorder: true
            property bool pillShowWallpaper: true
            property bool pillShowScratch: true
            property bool pillShowLauncher: true
            property bool pillShowEmoji: true
            property bool pillShowPower: true
            property bool pillShowTimer: true
            property bool pillShowAi: true
            property bool pillShowFileTray: true
            property bool waybarShowLoad: true
            property bool waybarShowAudio: true
            property bool waybarShowBattery: true
            property bool waybarShowWifi: true
            property bool waybarShowBluetooth: true
            property bool waybarShowInbox: true
            property bool waybarShowAwake: true
            property bool waybarShowMedia: true
            property bool waybarShowWeather: true
            property bool waybarShowTray: true
            property bool waybarShowLayout: true
            property bool waybarShowBrightness: true
            property bool waybarLeftLoad: true
            property bool waybarLeftAudio: false
            property bool waybarLeftBattery: false
            property bool waybarLeftWifi: false
            property bool waybarLeftBluetooth: false
            property bool waybarLeftInbox: false
            property bool waybarLeftAwake: false
            property bool waybarLeftMedia: false
            property bool waybarLeftWeather: false
            property bool waybarLeftTray: false
            property bool waybarLeftLayout: false
            property bool waybarLeftBrightness: false
            property string waybarFaceWeather: "full"
            property string waybarFaceBrightness: "full"
            property string waybarFaceAudio: "full"
            property string waybarFaceBattery: "full"
            property string waybarFaceWifi: "full"
            property string waybarFaceMedia: "full"
            property string waybarModuleOrder: "load,weather,brightness,audio,battery,awake,layout,wifi,bluetooth,tray,inbox,media"
            property bool waybarEditMode: false
            property bool lyricsInMedia: true
            property bool desktopWidgets: true
            property string desktopLayout: "clock=0.030,0.070;weather=0.640,0.070;calendar=0.800,0.070;worldclock=0.440,0.070;todo=0.030,0.480;notes=0.790,0.560;visualizer=0.360,0.800"
            property bool lockShowAvatar: true
            property bool lockShowWifi: true
            property bool lockShowBattery: true
            property bool lockShowMedia: true
            property int lockBlur: 64
            property string lockBackground: "capture"
            property string lockMethod: "hyprlock"
            property string lockAvatarPath: ""

        }
    }

}
