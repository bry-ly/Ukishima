pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property var seenIds: ({})
    property var arrivalMs: ({})
    property var popups: []
    property int tick: 0
    property var expandedApps: ({})
    property var history: []
    property var userDismissed: ({})
    property var expireAt: ({})
    property var hookedIds: ({})

    readonly property var tracked: server.trackedNotifications.values
    readonly property int count: tracked.length + history.length

    readonly property bool toastCritical: popups.some(function(p) {
        return p.urgency === NotificationUrgency.Critical;
    })

    readonly property var shownPopup: {
        for (var i = 0; i < popups.length; i++)
            if (popups[i].urgency === NotificationUrgency.Critical)
                return popups[i];
        return popups.length > 0 ? popups[popups.length - 1] : null;
    }

    //* Sender identity for display/grouping. Shell-internal senders used to
    // stamp "Ukishima"/"Atoll"/"Pill" as the app name; canonicalise away so
    // they never render as a brand label (new senders use functional names:
    // Battery, Screenshot, Recording, ...).
    function displayApp(n) {
        if (!n) return "";
        var a = (n.appName !== undefined && n.appName !== null) ? n.appName : (n.app || "");
        var low = a.toLowerCase();
        return (low === "atoll" || low === "ukishima" || low === "pill") ? "" : a;
    }

    function appKey(n) {
        if (!n) return "app:system";
        var d = n.desktopEntry || "";
        if (d.length) return "de:" + d.toLowerCase();
        return "app:" + ((displayApp(n) || "System").toLowerCase());
    }

    function armPopup(n) {
        if (!n || n.urgency === NotificationUrgency.Critical)
            return 0;
        var now = Date.now();
        var exp = expireAt[n.id] || 0;
        var dl = exp > now ? exp : now + (n.urgency === NotificationUrgency.Low ? 4000 : 5000);
        var e = Object.assign({}, expireAt);
        e[n.id] = dl;
        expireAt = e;
        return dl;
    }

    function dismissNotif(n) {
        if (n) dismissEntry({ items: [n] });
    }

    //* Set the user-dismissed flag without closing yet. Called before
    //* invoking an action: invocation can let the sender exit and the
    //* server close the notification (re-entrantly), and that close must
    //* already see the flag or the entry lands in history.
    function markDismissed(n) {
        if (!n) return;
        var d = Object.assign({}, userDismissed);
        d[n.id] = true;
        userDismissed = d;
    }

    readonly property int unread: {
        var u = 0;
        for (var i = 0; i < tracked.length; i++)
            if (!seenIds[tracked[i].id] && !userDismissed[tracked[i].id]) u++;
        return u;
    }

    readonly property var groups: {
        var map = {};
        var order = [];
        function bucket(key) {
            if (map[key] === undefined) { map[key] = { key: key, items: [] }; order.push(key); }
            return map[key];
        }
        for (var i = 0; i < tracked.length; i++) {
            var n = tracked[i];
            if (userDismissed[n.id]) continue;
            bucket(appKey(n)).items.push({ live: true, n: n, t: arrivalMs[n.id] || 0 });
        }
        for (var j = 0; j < history.length; j++) {
            var h = history[j];
            bucket(h.key || appKey(h)).items.push({ live: false, n: h, t: h.ts || 0 });
        }
        function coalesce(list, it) {
            for (var k = list.length - 1; k >= 0; k--) {
                var e = list[k];
                if (e.n.summary === it.n.summary && e.n.body === it.n.body
                    && Math.abs((e.t || 0) - (it.t || 0)) <= 600000) {
                    e.count++;
                    e.items.push(it.n);
                    e.live = e.live || it.live;
                    return;
                }
            }
            list.push({ live: it.live, n: it.n, count: 1, items: [it.n], t: it.t });
        }
        var gs = order.map(function(key) {
            var items = map[key].items;
            items.sort(function(a, b) { return b.t - a.t; });
            var criticals = [];
            var entries = [];
            for (var k = 0; k < items.length; k++)
                coalesce(items[k].n.urgency === NotificationUrgency.Critical ? criticals : entries, items[k]);
            var disp = displayApp(items[0].n);
            return {
                key: key,
                app: disp.length ? disp : "System",
                count: items.length,
                t: items[0].t,
                newest: items[0].n,
                preview: entries.length > 0 ? entries[0].n : null,
                criticals: criticals,
                entries: entries
            };
        });
        gs.sort(function(a, b) { return b.t - a.t; });
        return gs;
    }

    function iconFor(n) {
        if (!n) return "";
        var img = n.image || "";
        var names = [];
        if (img.indexOf("image://icon/") === 0) {
            names.push(img.substring(13));
        } else if (img.length && !/\.svg$/i.test(img)) {
            return img;
        }
        names.push(n.appIcon, n.desktopEntry, (n.appName || n.app || "").toLowerCase());
        for (var i = 0; i < names.length; i++) {
            var nm = names[i];
            if (!nm || !nm.length) continue;
            if (nm.indexOf("/") === 0 || nm.indexOf("file://") === 0) return nm;
            var p = Quickshell.iconPath(nm, true);
            if (p.length) return p;
        }
        return "";
    }

    function durableImage(u) {
        var s = (u === undefined || u === null) ? "" : String(u);
        if (s.length === 0)
            return "";
        if (/^image:\/\/qsimage\//i.test(s))
            return "";
        if (s.indexOf("image://icon/") === 0)
            return s;
        if (s.indexOf("file://") === 0 || s.indexOf("/") === 0)
            return s;
        if (/^[a-z][a-z0-9+.-]*:/i.test(s))
            return s;
        return "";
    }

    function scrubHistory() {
        var h = root.history;
        if (!h || h.length === 0)
            return;
        var out = [];
        var changed = false;
        for (var i = 0; i < h.length; i++) {
            var d = root.durableImage(h[i].image);
            if (d === h[i].image) {
                out.push(h[i]);
            } else {
                changed = true;
                out.push(Object.assign({}, h[i], { image: d }));
            }
        }
        if (changed)
            root.history = out;
    }

    function dismissEntry(e) {
        if (!e || !e.items) return;
        var d = Object.assign({}, userDismissed);
        var gone = {};
        var live = [];
        for (var i = 0; i < e.items.length; i++) {
            var n = e.items[i];
            if (typeof n.dismiss === "function") {
                d[n.id] = true;
                live.push(n);
            } else {
                gone[n.id] = true;
            }
        }
        root.userDismissed = d;
        for (var j = 0; j < live.length; j++) live[j].dismiss();
        root.history = root.history.filter(function(h) { return !gone[h.id]; });
    }

    function raiseWindow(n) {
        if (!n) return;
        var token = String(n.desktopEntry && n.desktopEntry.length ? n.desktopEntry : (n.appName || "")).toLowerCase();
        if (token.length === 0) return;
        var bare = token.replace(/\.desktop$/, "");
        var wins = Wm.windows || [];
        for (var i = 0; i < wins.length; i++) {
            var app = String(wins[i].appId || "").toLowerCase();
            if (app.indexOf(bare) >= 0) {
                Wm.focusWindow(wins[i]);
                return;
            }
        }
    }

    function activateNotif(n) {
        if (!n) return;
        root.markDismissed(n);
        var acts = n.actions || [];
        for (var i = 0; i < acts.length; i++) {
            if (acts[i].identifier === "default") {
                acts[i].invoke();
                break;
            }
        }
        raiseWindow(n);
    }

    //* Mark every live item of an entry handled before invoking anything:
    //* invocation can re-entrantly close the sender's notifications, and
    //* those closes must already see the flag (see markDismissed).
    function markEntryDismissed(e) {
        if (!e || !e.items) return;
        for (var i = 0; i < e.items.length; i++)
            if (typeof e.items[i].dismiss === "function")
                markDismissed(e.items[i]);
    }

    function activateEntry(e) {
        if (!e || !e.n) return;
        root.markEntryDismissed(e);
        activateNotif(e.n);
        dismissEntry(e);
    }

    function invokeEntryAction(e, act) {
        if (!e || !act) return;
        root.markEntryDismissed(e);
        act.invoke();
        if (act.identifier === "default")
            raiseWindow(e.n);
        dismissEntry(e);
    }

    function dismissApp(key) {
        var doomed = tracked.filter(function(n) { return appKey(n) === key; });
        var d = Object.assign({}, userDismissed);
        for (var i = 0; i < doomed.length; i++) d[doomed[i].id] = true;
        root.userDismissed = d;
        for (var j = 0; j < doomed.length; j++) doomed[j].dismiss();
        root.history = root.history.filter(function(h) { return (h.key || appKey(h)) !== key; });
    }

    function markAllSeen() {
        var m = {};
        for (var i = 0; i < tracked.length; i++) m[tracked[i].id] = true;
        root.seenIds = m;
    }

    function clearAll() {
        var l = tracked.slice();
        var d = Object.assign({}, userDismissed);
        for (var i = 0; i < l.length; i++) d[l[i].id] = true;
        root.userDismissed = d;
        for (var j = 0; j < l.length; j++) l[j].dismiss();
        root.history = [];
        root.popups = [];
    }

    function removePopup(n) {
        root.popups = root.popups.filter(function(p) { return p !== n; });
        if (n && expireAt[n.id] !== undefined) {
            var e = Object.assign({}, expireAt);
            delete e[n.id];
            expireAt = e;
        }
    }

    function clearPopups() {
        root.popups = [];
    }

    function toggleExpanded(key, currently) {
        var e = Object.assign({}, expandedApps);
        e[key] = !currently;
        root.expandedApps = e;
    }

    function hookClosed(n) {
        if (root.hookedIds[n.id])
            return;
        var hooked = Object.assign({}, root.hookedIds);
        hooked[n.id] = true;
        root.hookedIds = hooked;
        n.closed.connect(function(reason) {
            // Archive everything not dismissed by the user in our UI,
            // including sender-withdrawn closes: the server rarely
            // auto-expires default-timeout notifications, so gating on
            // Expired alone would starve history.
            if (!root.userDismissed[n.id])
                root.history = [{
                    app: root.displayApp(n),
                    key: root.appKey(n),
                    summary: n.summary,
                    body: n.body,
                    appIcon: n.appIcon,
                    desktopEntry: n.desktopEntry,
                    image: root.durableImage(n.image),
                    urgency: n.urgency,
                    ts: root.arrivalMs[n.id] || Date.now(),
                    id: "h" + n.id + "-" + Date.now()
                }].concat(root.history).slice(0, 50);
            else {
                var du = Object.assign({}, root.userDismissed);
                delete du[n.id];
                root.userDismissed = du;
            }
            root.removePopup(n);
            var b = Object.assign({}, root.arrivalMs);
            delete b[n.id];
            root.arrivalMs = b;
            var sm = Object.assign({}, root.seenIds);
            delete sm[n.id];
            root.seenIds = sm;
            var c = Object.assign({}, root.expireAt);
            delete c[n.id];
            root.expireAt = c;
            var h = Object.assign({}, root.hookedIds);
            delete h[n.id];
            root.hookedIds = h;
        });
    }

    function ageLabel(n) {
        void root.tick;
        var t = arrivalMs[n.id] || n.ts;
        if (!t) return "";
        var m = Math.floor((Date.now() - t) / 60000);
        if (m < 1) return "now";
        if (m < 60) return m + "m";
        var h = Math.floor(m / 60);
        if (h < 24) return h + "h";
        return Math.floor(h / 24) + "d";
    }

    Timer {
        interval: 30000
        running: root.tracked.length > 0
        repeat: true
        onTriggered: root.tick++
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true

        Component.onCompleted: {
            root.scrubHistory();
            var l = trackedNotifications.values;
            var a = Object.assign({}, root.arrivalMs);
            for (var i = 0; i < l.length; i++) {
                if (!a[l[i].id]) a[l[i].id] = Date.now();
                root.hookClosed(l[i]);
            }
            root.arrivalMs = a;
        }

        onNotification: function(n) {
            var a = Object.assign({}, root.arrivalMs);
            a[n.id] = Date.now();
            root.arrivalMs = a;
            var critical = n.urgency === NotificationUrgency.Critical;
            var e = Object.assign({}, root.expireAt);
            e[n.id] = critical ? 0 : Date.now() + (n.urgency === NotificationUrgency.Low ? 4000 : 5000);
            root.expireAt = e;
            n.tracked = true;
            root.hookClosed(n);
            if (!Flags.dnd || critical) {
                var next = root.popups.concat([n]);
                while (next.length > 3) {
                    var idx = -1;
                    for (var i = 0; i < next.length; i++)
                        if (next[i].urgency !== NotificationUrgency.Critical) { idx = i; break; }
                    if (idx >= 0)
                        next.splice(idx, 1);
                    else if (next.length > 5)
                        next.splice(1, 1); // keep the shown (first) critical
                    else
                        break;
                }
                root.popups = next;
            }
        }
    }
}
