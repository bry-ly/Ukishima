pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Live wallpaper-derived palette. matugen writes a small colour JSON on every
 * wallpaper change (via wallcolors.py) and this singleton watches it, so the
 * tokens update the moment the wallpaper does. Theme reads these only while the
 * dynamic-palette flag is on; otherwise the curated washi hex wins. Defaults are
 * a warm fallback so a missing file still yields a usable scheme. Surfaces and
 * the accent ramp come from here; text stays locked in Theme for contrast.
 */
Singleton {
    id: root

    readonly property string surface: adapter.surface
    readonly property string surfaceContainerLow: adapter.surface_container_low
    readonly property string surfaceContainerHigh: adapter.surface_container_high
    readonly property string surfaceContainerHighest: adapter.surface_container_highest
    readonly property string primary: adapter.primary
    readonly property string primaryContainer: adapter.primary_container
    readonly property string onPrimaryContainer: adapter.on_primary_container
    readonly property string outlineVariant: adapter.outline_variant
    readonly property string cream: adapter.cream
    readonly property string bright: adapter.bright
    readonly property string subtle: adapter.subtle
    readonly property string dim: adapter.dim
    readonly property string faint: adapter.faint
    readonly property string iconDim: lifted(adapter.icon_dim, adapter.surface_container_high, 3.0)
    readonly property string tickRest: lifted(adapter.tick_rest, adapter.surface_container_high, 3.0)

    /**
     * Matugen role mapping (or a palette cached by an older install) can hand
     * back a glyph tint that sits within a hair of the surface it is drawn on:
     * the current wallpaper produced icon_dim == surface_container_high, so
     * every resting glyph vanished until hover repainted it cream. Lift any
     * token under a 3:1 floor toward white, keeping its hue, so the shell stays
     * readable whatever the file says.
     */
    function lifted(hex, bg, ratio) {
        function lin(v) {
            v /= 255;
            return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        }
        function rgbOf(c) {
            var h = String(c).replace("#", "");
            if (h.length === 8)
                h = h.slice(2);
            if (h.length !== 6)
                return null;
            return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)];
        }
        function lum(v) {
            return 0.2126 * lin(v[0]) + 0.7152 * lin(v[1]) + 0.0722 * lin(v[2]);
        }
        function hex2(v) {
            var n = Math.round(v).toString(16);
            return n.length < 2 ? "0" + n : n;
        }
        var fg = rgbOf(hex), back = rgbOf(bg);
        if (!fg || !back)
            return hex;
        for (var i = 0; i < 24; i++) {
            var hi = Math.max(lum(fg), lum(back));
            var lo = Math.min(lum(fg), lum(back));
            if ((hi + 0.05) / (lo + 0.05) >= ratio)
                break;
            fg = [fg[0] + (255 - fg[0]) * 0.12,
                  fg[1] + (255 - fg[1]) * 0.12,
                  fg[2] + (255 - fg[2]) * 0.12];
        }
        return "#" + hex2(fg[0]) + hex2(fg[1]) + hex2(fg[2]);
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/ukishima/colors.json"
        blockLoading: true
        watchChanges: true
        printErrors: false

        onFileChanged: reload()

        JsonAdapter {
            id: adapter
            property string surface: "#18120b"
            property string surface_container: "#251f17"
            property string surface_container_low: "#211b13"
            property string surface_container_high: "#302921"
            property string surface_container_highest: "#3b342b"
            property string primary: "#f5bd6f"
            property string primary_container: "#633f00"
            property string on_primary_container: "#ffddb3"
            property string outline_variant: "#4f4539"
            property string cream: "#e6d6cb"
            property string bright: "#fff6f0"
            property string subtle: "#b9a99e"
            property string dim: "#8a7d74"
            property string faint: "#6f635b"
            property string icon_dim: "#cdbfb4"
            property string tick_rest: "#cbb6a3"
        }
    }
}
