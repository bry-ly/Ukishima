var WAYBAR_STYLES = ["flat", "rail", "islands", "capsule", "minimal"];
var WAYBAR_HEIGHTS = { compact: 34, standard: 38, tall: 44 };
var WAYBAR_HEIGHT_ORDER = ["compact", "standard", "tall"];
var WAYBAR_DENSITIES = { tight: 0.82, regular: 1, roomy: 1.24 };
var WAYBAR_DENSITY_ORDER = ["tight", "regular", "roomy"];
var WAYBAR_WORKSPACE_STYLES = ["auto", "numbers", "kanji"];
var WAYBAR_MODULE_KEYS = ["load", "audio", "battery", "wifi", "bluetooth", "inbox", "awake", "media"];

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

function workspaceStyle(value) {
    return WAYBAR_WORKSPACE_STYLES.indexOf(value) >= 0 ? value : "auto";
}

function useKanji(styleValue, wsStyle) {
    var ws = workspaceStyle(wsStyle);
    if (ws === "kanji")
        return true;
    if (ws === "numbers")
        return false;
    return style(styleValue) === "rail";
}

function workspaceLabel(name) {
    var t = String(name);
    if (t.indexOf("special:") === 0) {
        var rest = t.slice(8);
        return rest ? rest.slice(0, 2).toUpperCase() : "SP";
    }
    return t;
}

var KANJI_DIGITS = ["", "壱", "弐", "参", "肆", "伍", "陸", "柒", "捌", "玖"];

function kanji(name) {
    var t = String(name);
    if (t.indexOf("special:") === 0)
        return "特";
    var n = parseInt(t, 10);
    if (!isFinite(n) || n <= 0 || n > 99)
        return t;
    if (n < 10)
        return KANJI_DIGITS[n];
    var tens = Math.floor(n / 10);
    var ones = n % 10;
    return (tens === 1 ? "拾" : KANJI_DIGITS[tens] + "拾") + (ones ? KANJI_DIGITS[ones] : "");
}

function workspaceText(name, styleValue, wsStyle) {
    return useKanji(styleValue, wsStyle) ? kanji(name) : workspaceLabel(name);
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
        WAYBAR_WORKSPACE_STYLES: WAYBAR_WORKSPACE_STYLES,
        WAYBAR_MODULE_KEYS: WAYBAR_MODULE_KEYS,
        style: style,
        heightPx: heightPx,
        density: density,
        workspaceStyle: workspaceStyle,
        useKanji: useKanji,
        workspaceLabel: workspaceLabel,
        kanji: kanji,
        workspaceText: workspaceText,
        specialName: specialName
    };
}
