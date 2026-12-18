
function pad2(n) {
    return String(n).padStart(2, "0");
}

function fmtDuration(sec) {
    if (!(sec > 0))
        return "0:00";
    var t = Math.floor(sec);
    return Math.floor(t / 60) + ":" + pad2(t % 60);
}

/** Recording clock: fixed-width MM:SS (H:MM:SS past an hour). */
function fmtRecDuration(sec) {
    var t = Math.max(0, Math.floor(sec || 0));
    var h = Math.floor(t / 3600);
    var m = Math.floor((t % 3600) / 60);
    var s = t % 60;
    return h > 0 ? h + ":" + pad2(m) + ":" + pad2(s) : pad2(m) + ":" + pad2(s);
}

function batteryPct(d) {
    if (!d || d.battery === undefined || d.battery === null || d.battery <= 0)
        return -1;
    var b = d.battery;
    if (b <= 1)
        b = b * 100;
    return Math.round(b);
}