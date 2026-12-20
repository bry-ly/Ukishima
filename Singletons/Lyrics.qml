pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Synced lyrics via LRCLIB (lrclib.net). Fetches on track change, caches the
// raw LRC under ~/.cache/atoll/lyrics/, parses [mm:ss.xx] lines, and tracks
// the active line from the MPRIS player position.
Singleton {
    id: root

    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/atoll/lyrics"

    property bool ready: false
    property bool loading: false
    property var lines: []
    property int activeIndex: -1
    property string loadedKey: ""
    property string pendingKey: ""

    readonly property bool enabled: Flags.lyricsInMedia
    readonly property string displayArtist: Players.artist

    function hashKey(s) {
        var h = 5381;
        for (var i = 0; i < s.length; i++)
            h = ((h << 5) + h + s.charCodeAt(i)) >>> 0;
        return ("00000000" + h.toString(16)).slice(-8);
    }

    function keyOf() {
        if (!Players.has || Players.live)
            return "";
        var title = Players.title || "";
        var artist = Players.artist || "";
        if (title.length === 0)
            return "";
        var dur = Math.round(Players.lengthSec || 0);
        return root.hashKey(title.toLowerCase() + "|" + artist.toLowerCase() + "|" + dur) + "-" + dur;
    }

    function schedule() {
        var k = root.keyOf();
        if (k.length === 0) {
            root.pendingKey = "";
            root.loadedKey = "";
            root.ready = false;
            root.loading = false;
            root.lines = [];
            root.activeIndex = -1;
            debounce.stop();
            return;
        }
        if (k === root.loadedKey)
            return;
        root.pendingKey = k;
        debounce.restart();
    }

    onDisplayArtistChanged: root.schedule()
    Connections {
        target: Players
        function onTitleChanged() { root.schedule(); }
        function onLengthSecChanged() { root.schedule(); }
        function onTrackKeyChanged() { root.schedule(); }
    }

    Timer {
        id: debounce
        interval: 500
        onTriggered: root.loadFor(root.pendingKey)
    }

    function loadFor(k) {
        if (!k || k.length === 0 || k === root.loadedKey)
            return;
        root.loading = true;
        root.ready = false;
        root.lines = [];
        root.activeIndex = -1;
        cacheView.path = root.cacheDir + "/" + k + ".lrc";
        root.cacheKey = k;
        cacheView.reload();
    }

    property string cacheKey: ""

    FileView {
        id: cacheView
        path: ""
        blockLoading: false
        printErrors: false

        onLoaded: {
            if (root.cacheKey !== root.pendingKey)
                return;
            var text = cacheView.text();
            if (root.applyLrc(text, root.cacheKey)) {
                root.loading = false;
                return;
            }
            root.fetchNetwork(root.cacheKey);
        }

        onLoadFailed: function (error) {
            if (root.cacheKey === root.pendingKey)
                root.fetchNetwork(root.cacheKey);
        }
    }

    function fetchNetwork(k) {
        var title = Players.title || "";
        var artist = Players.artist || "";
        var dur = Math.round(Players.lengthSec || 0);
        var url = "https://lrclib.net/api/get?track_name=" + encodeURIComponent(title)
            + "&artist_name=" + encodeURIComponent(artist)
            + "&duration=" + dur;
        root.httpGet(url, function (status, text) {
            if (k !== root.pendingKey)
                return;
            var lrc = "";
            if (status === 200 && text) {
                try {
                    var j = JSON.parse(text);
                    lrc = j.syncedLyrics || "";
                } catch (e) { }
            }
            if (lrc.length > 0) {
                root.gotLrc(k, lrc);
                return;
            }
            var surl = "https://lrclib.net/api/search?track_name=" + encodeURIComponent(title)
                + "&artist_name=" + encodeURIComponent(artist);
            root.httpGet(surl, function (status2, text2) {
                if (k !== root.pendingKey)
                    return;
                var lrc2 = "";
                if (status2 === 200 && text2) {
                    try {
                        var arr = JSON.parse(text2);
                        for (var i = 0; i < arr.length; i++) {
                            if (arr[i].syncedLyrics && arr[i].syncedLyrics.length > 0) {
                                lrc2 = arr[i].syncedLyrics;
                                break;
                            }
                        }
                    } catch (e) { }
                }
                if (lrc2.length > 0)
                    root.gotLrc(k, lrc2);
                else
                    root.failFor(k);
            });
        });
    }

    function gotLrc(k, lrc) {
        if (root.applyLrc(lrc, k)) {
            cacheView.path = root.cacheDir + "/" + k + ".lrc";
            cacheView.setText(lrc);
        } else {
            root.failFor(k);
        }
        root.loading = false;
    }

    function failFor(k) {
        if (k !== root.pendingKey)
            return;
        root.loadedKey = k;
        root.ready = false;
        root.loading = false;
        root.lines = [];
        root.activeIndex = -1;
    }

    function applyLrc(text, k) {
        var parsed = root.parseLrc(text || "");
        if (parsed.length === 0)
            return false;
        root.lines = parsed;
        root.loadedKey = k;
        root.ready = true;
        root.activeIndex = -1;
        root.updateActive();
        return true;
    }

    function parseLrc(text) {
        var out = [];
        var re = /\[(\d+):(\d+(?:\.\d+)?)\](.*)/g;
        var lines = text.split("\n");
        for (var i = 0; i < lines.length; i++) {
            var m = lines[i].match(re);
            if (!m)
                continue;
            re.lastIndex = 0;
            var mm = /\[(\d+):(\d+(?:\.\d+)?)\](.*)/.exec(lines[i]);
            if (!mm)
                continue;
            var t = Number(mm[1]) * 60 + Number(mm[2]);
            if (isFinite(t))
                out.push({ t: t, text: mm[3].trim() });
        }
        out.sort(function (a, b) { return a.t - b.t; });
        return out;
    }

    function httpGet(url, cb) {
        var xhr = new XMLHttpRequest();
        xhr.timeout = 10000;
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            cb(xhr.status, xhr.responseText || "");
        };
        xhr.open("GET", url);
        try { xhr.setRequestHeader("User-Agent", "Atoll/2.0 (quickshell lyrics)"); } catch (e) { }
        xhr.send();
    }

    function updateActive() {
        if (!root.ready || root.lines.length === 0)
            return;
        var pos = Players.active ? (Players.active.position || 0) : 0;
        var t = pos + 0.15;
        var lo = 0, hi = root.lines.length - 1, ans = -1;
        while (lo <= hi) {
            var mid = (lo + hi) >> 1;
            if (root.lines[mid].t <= t) {
                ans = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        if (ans !== root.activeIndex)
            root.activeIndex = ans;
    }

    Timer {
        interval: 250
        running: root.ready
        repeat: true
        onTriggered: root.updateActive()
    }

    Component.onCompleted: {
        mkdirProc.running = true;
        root.schedule();
    }

    Process {
        id: mkdirProc
        command: ["mkdir", "-p", root.cacheDir]
    }
}
