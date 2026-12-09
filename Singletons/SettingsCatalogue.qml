pragma Singleton
import QtQuick
import Quickshell

/**
 * Every labelled settings row, flattened for the window's search.
 *
 * The pages are Loaders: their rows do not exist until a page is shown, so
 * search cannot discover them by walking the loaded item. This catalogue is
 * generated from the page sources' literal row labels and kept beside the
 * page definitions; a row whose label is computed at runtime is simply not
 * listed, and search still finds its page by keyword.
 */
Singleton {
    id: root

    readonly property var entries: [
        { label: "Time format", page: "barIsland", category: "Bar & Island" },
        { label: "Clock seconds", page: "barIsland", category: "Bar & Island" },
        { label: "Japanese glyphs", page: "barIsland", category: "Bar & Island" },
        { label: "Clock icon", page: "barIsland", category: "Bar & Island" },
        { label: "Music visualizer", page: "barIsland", category: "Bar & Island" },
        { label: "Expand", page: "barIsland", category: "Bar & Island" },
        { label: "Dock", page: "barIsland", category: "Bar & Island" },
        { label: "System monitor", page: "barIsland", category: "Bar & Island" },
        { label: "AI usage", page: "barIsland", category: "Bar & Island" },
        { label: "Recorder", page: "barIsland", category: "Bar & Island" },
        { label: "Timer", page: "barIsland", category: "Bar & Island" },
        { label: "Wallpaper", page: "barIsland", category: "Bar & Island" },
        { label: "Scratchpad", page: "barIsland", category: "Bar & Island" },
        { label: "Launcher", page: "barIsland", category: "Bar & Island" },
        { label: "Emoji", page: "barIsland", category: "Bar & Island" },
        { label: "File tray", page: "barIsland", category: "Bar & Island" },
        { label: "Power", page: "barIsland", category: "Bar & Island" },
        { label: "Theme", page: "appearance", category: "Appearance" },
        { label: "OLED", page: "appearance", category: "Appearance" },
        { label: "Wallpaper", page: "appearance", category: "Appearance" },
        { label: "Manual palette", page: "appearance", category: "Appearance" },
        { label: "Accent colour", page: "appearance", category: "Appearance" },
        { label: "Transparency mode", page: "appearance", category: "Appearance" },
        { label: "Contrast", page: "appearance", category: "Appearance" },
        { label: "Font colour", page: "appearance", category: "Appearance" },
        { label: "UI font", page: "appearance", category: "Appearance" },
        { label: "Pill display", page: "appearance", category: "Appearance" },
        { label: "Battery percentage", page: "appearance", category: "Appearance" },
        { label: "Media player", page: "appearance", category: "Appearance" },
        { label: "Mixer", page: "appearance", category: "Appearance" },
        { label: "System monitor", page: "appearance", category: "Appearance" },
        { label: "Scratchpad", page: "appearance", category: "Appearance" },
        { label: "Lock screen", page: "appearance", category: "Appearance" },
        { label: "Style", page: "motion", category: "Motion" },
        { label: "Reduce motion", page: "motion", category: "Motion" },
        { label: "UI scale", page: "interface", category: "Interface" },
        { label: "Auto hide", page: "interface", category: "Interface" },
        { label: "Memory saver", page: "interface", category: "Interface" },
        { label: "Window gap", page: "interface", category: "Interface" },
        { label: "Workspace OSD", page: "interface", category: "Interface" },
        { label: "Walk stops", page: "interface", category: "Interface" },
        { label: "Method & backdrop", page: "lock", category: "Lock Screen" },
        { label: "Avatar", page: "lock", category: "Lock Screen" },
        { label: "Wi-Fi", page: "lock", category: "Lock Screen" },
        { label: "Battery", page: "lock", category: "Lock Screen" },
        { label: "Media player", page: "lock", category: "Lock Screen" },
        { label: "Auto-hide", page: "dock", category: "Dock" },
        { label: "UI scale", page: "dock", category: "Dock" },
        { label: "Window gap", page: "dock", category: "Dock" },
        { label: "Minimal dock", page: "dock", category: "Dock" },
        { label: "Dock theme", page: "dock", category: "Dock" },
        { label: "OLED", page: "dock", category: "Dock" },
        { label: "Dock glass", page: "dock", category: "Dock" },
        { label: "Manual hue", page: "dock", category: "Dock" },
        { label: "Pinned apps", page: "dock", category: "Dock" },
        { label: "Style", page: "dock", category: "Dock" },
        { label: "Ukishima", page: "systemSettings", category: "System" },
        { label: "Device name", page: "profileDetails", category: "Profile" },
        { label: "Operating system", page: "profileDetails", category: "Profile" },
        { label: "Kernel", page: "profileDetails", category: "Profile" },
        { label: "Uptime", page: "profileDetails", category: "Profile" },
        { label: "Processor", page: "profileDetails", category: "Profile" },
        { label: "Graphics", page: "profileDetails", category: "Profile" },
        { label: "Memory", page: "profileDetails", category: "Profile" },
        { label: "Disk", page: "profileDetails", category: "Profile" },
        { label: "Desktop", page: "profileDetails", category: "Profile" },
        { label: "Login shell", page: "profileDetails", category: "Profile" },
        { label: "Packages", page: "profileDetails", category: "Profile" },
        { label: "Theme", page: "profileDetails", category: "Profile" },
        { label: "Accent", page: "profileDetails", category: "Profile" },
        { label: "UI scale", page: "profileDetails", category: "Profile" },
        { label: "UI font", page: "profileDetails", category: "Profile" },
        { label: "Motion", page: "profileDetails", category: "Profile" }
    ]

    /**
     * Extra search terms for rows whose label alone would miss the query
     * ("12" for Time format, "blur" for Transparency mode). Regenerate the
     * entries with scripts/gen-settings-catalogue.py; this map is kept by hand.
     */
    readonly property var hints: ({
        "Time format": "12-hour 24-hour clock",
        "Theme": "dark light dynamic manual palette",
        "Transparency mode": "glass blur transparent",
        "Accent colour": "hue saturation color",
        "Pill display": "minimal classic system status strip",
        "Battery percentage": "battery number",
        "UI scale": "scale size zoom",
        "UI font": "font family typeface",
        "Wallpaper": "background image video",
        "OLED": "black true black",
        "Lock screen": "hyprlock swaylock"
    })
}
