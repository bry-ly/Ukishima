var WAYBAR_STYLES = ["flat", "rail", "islands", "capsule", "minimal"];
var WAYBAR_HEIGHTS = { compact: 34, standard: 38, tall: 44 };
var WAYBAR_HEIGHT_ORDER = ["compact", "standard", "tall"];
var WAYBAR_DENSITIES = { tight: 0.82, regular: 1, roomy: 1.24 };
var WAYBAR_DENSITY_ORDER = ["tight", "regular", "roomy"];
var WAYBAR_MODULE_KEYS = ["load", "audio", "battery", "wifi", "bluetooth", "inbox", "awake", "media"];
var WAYBAR_FACES = ["full", "glyph", "text"];

function style(value) {
    return WAYBAR_STYLES.indexOf(value) >= 0 ? value : "flat";
}

function heightPx(value) {
    return Object.prototype.hasOwnProperty.call(WAYBAR_HEIGHTS, value)
        ? WAYBAR_HEIGHTS[value] : WAYBAR_HEIGHTS.standard;
}

function density(value) {
    return Object.prototype.hasOwnProperty.call(WAYBAR_DENSITIES, value)
        ? WAYBAR_DENSITIES[value] : WAYBAR_DENSITIES.regular;
}

function faceOf(value) {
    return WAYBAR_FACES.indexOf(value) >= 0 ? value : "full";
}

function workspaceLabel(name) {
    var t = String(name);
    if (t.indexOf("special:") === 0) {
        var rest = t.slice(8);
        return rest ? rest.slice(0, 2).toUpperCase() : "SP";
    }
    return t;
}

function specialName(name) {
    var t = String(name);
    if (t.indexOf("special:") === 0)
        t = t.slice(8);
    if (!t)
        return "";
    if (t === "minimized")
        return "Minimized";
    if (t === "private")
        return "Private";
    if (t === "stash")
        return "Stash";
    return t.charAt(0).toUpperCase() + t.slice(1);
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        WAYBAR_STYLES: WAYBAR_STYLES,
        WAYBAR_HEIGHTS: WAYBAR_HEIGHTS,
        WAYBAR_HEIGHT_ORDER: WAYBAR_HEIGHT_ORDER,
        WAYBAR_DENSITIES: WAYBAR_DENSITIES,
        WAYBAR_DENSITY_ORDER: WAYBAR_DENSITY_ORDER,
        WAYBAR_MODULE_KEYS: WAYBAR_MODULE_KEYS,
        WAYBAR_FACES: WAYBAR_FACES,
        style: style,
        heightPx: heightPx,
        density: density,
        faceOf: faceOf,
        workspaceLabel: workspaceLabel,
        specialName: specialName
    };
}
