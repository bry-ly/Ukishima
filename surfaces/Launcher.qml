pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../Singletons"
import "../lib/fuzzy.js" as Fuzzy
import "../lib/calc.js" as Calc
import "../lib/apps.js" as Apps
import "../lib/util.js" as Util
import "../components"
import "../components/launcher"

PillSurface {
    id: root

    mTop: 15
    mLeft: 11
    mRight: 11
    mBottom: 14

    readonly property string style: {
        const v = Flags.styleLauncher;
        return ["default", "tiles", "rail", "spotlight", "console"].indexOf(v) >= 0 ? v : "default";
    }

    readonly property var faceSpecs: ({
        default: { w: 360, h: 332 },
        tiles: { w: 424, h: 396 },
        rail: { w: 468, h: 344 },
        spotlight: { w: 456, h: 328 },
        console: { w: 420, h: 356 }
    })
    readonly property var faceSpec: root.faceSpecs[root.style] || root.faceSpecs.default
    readonly property real preferredW: root.faceSpec.w
    readonly property real preferredH: root.faceSpec.h

    property string query: ""
    property int selectedIndex: 0
    property var usage: ({})
    property int editIndex: -1
    property point lastPointer: Qt.point(-1, -1)
    property bool calcCopied: false

    readonly property var calc: Calc.evaluate(query)
    readonly property bool calcActive: calc.ok
    onQueryChanged: calcCopied = false

    readonly property string appimageScript: Config.hyprPath("scripts", "app-install.sh")

    Process { id: appimageProc }

    readonly property string usageFile: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ukishima/launcher-usage.json"

    readonly property var allEntries: Apps.visibleApps(DesktopEntries.applications.values)
    readonly property int totalCount: allEntries.length
    readonly property var results: Fuzzy.rank(allEntries, query, usage)

    readonly property var pinnedEntries: {
        const ids = Apps.resolvePins(root.allEntries, DockPins.pins);
        const out = [];
        for (let i = 0; i < ids.length; i++) {
            const e = Apps.byIdLoose(root.allEntries, ids[i]);
            if (e)
                out.push(e);
        }
        return out;
    }

    readonly property var editEntry: (root.editIndex >= 0 && root.editIndex < root.results.length)
        ? root.results[root.editIndex] : null

    readonly property point caretPoint: {
        void root.width;
        void root.height;
        void root.query;
        void root.style;
        const it = faceLoader.item;
        void faceLoader.item;
        if (it && it.caretPoint)
            return it.caretPoint;
        return Qt.point(root.width / 2, 16 * root.s);
    }
    readonly property real caretX: caretPoint.x
    readonly property real caretY: caretPoint.y

    ameForm: "caret"
    amePoint: Qt.point(caretX, caretY)

    function focusField() {
        const it = faceLoader.item;
        if (it && it.focusSearch)
            it.focusSearch();
    }

    function scheduleFocus() {
        Qt.callLater(function() {
            if (root.active && root.editIndex < 0)
                root.focusField();
        });
    }

    function focusEdit() {
        const it = faceLoader.item;
        if (it && it.focusEdit)
            it.focusEdit();
    }

    function copyResult() {
        if (!root.calcActive)
            return;
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | wl-copy", "_", root.calc.display]);
        root.calcCopied = true;
    }

    function appimageSlug(entry) {
        return entry && entry.id && entry.id.indexOf("pill-") === 0 ? entry.id.substring(5) : "";
    }

    function mapCategory(raw) {
        const order = [
            ["TerminalEmulator", "Terminal"], ["WebBrowser", "Browser"],
            ["InstantMessaging", "Chat"], ["Audio", "Media"], ["AudioVideo", "Media"],
            ["Video", "Media"], ["Game", "Game"], ["Development", "Dev"],
            ["Graphics", "Graphics"], ["Office", "Office"], ["Settings", "System"],
            ["System", "System"], ["Utility", "Tool"], ["Network", "Net"]
        ];
        const cats = String(raw).split(/[;,]/);
        for (let i = 0; i < order.length; i++)
            if (cats.includes(order[i][0]))
                return order[i][1];
        return "";
    }

    function secondary(entry) {
        if (!entry)
            return "";
        if (entry.genericName && entry.genericName.length > 0)
            return entry.genericName;
        if (entry.categories && entry.categories.length > 0)
            return root.mapCategory(entry.categories);
        return "";
    }

    function isAppImage(entry) {
        return !!(entry && entry.id && entry.id.indexOf("pill-") === 0);
    }

    function isPinned(entry) {
        return !!(entry && entry.id && DockPins.has(entry.id));
    }

    function togglePin(entry) {
        if (entry && entry.id)
            DockPins.toggle(entry.id);
    }

    function iconSource(entry) {
        if (!entry || !entry.icon)
            return "";
        const ic = entry.icon;
        if (root.isAppImage(entry) && ic.indexOf("/") === 0)
            return "file://" + ic;
        return Quickshell.iconPath(ic, true);
    }

    function launchEntry(entry) {
        if (!entry)
            return;
        if (entry.id) {
            root.usage[entry.id] = (root.usage[entry.id] || 0) + 1;
            usageStore.setText(JSON.stringify(root.usage));
        }
        entry.execute();
        root.requestClose();
    }

    function select(index) {
        if (root.results.length === 0)
            return;
        root.selectedIndex = Math.max(0, Math.min(root.results.length - 1, index));
        const it = faceLoader.item;
        if (it && it.revealSelection)
            it.revealSelection();
    }

    function move(delta) {
        if (root.results.length === 0)
            return;
        root.select(Util.stepIndex(root.results.length, root.selectedIndex, delta));
    }

    function moveAxis(dx, dy) {
        const it = faceLoader.item;
        if (it && it.step) {
            it.step(dx, dy);
            return;
        }
        if (dy !== 0)
            root.move(dy);
    }

    function activate() {
        if (root.calcActive) {
            root.copyResult();
            return;
        }
        if (root.results.length === 0 || root.selectedIndex < 0 || root.selectedIndex >= root.results.length)
            return;
        root.launchEntry(root.results[root.selectedIndex]);
    }

    function activateIndex(index) {
        if (root.results.length === 0 || index < 0 || index >= root.results.length)
            return;
        root.selectedIndex = index;
        root.launchEntry(root.results[index]);
    }

    function rowMenu(entry, index) {
        if (!entry)
            return;
        if (root.isAppImage(entry)) {
            root.editIndex = root.editIndex === index ? -1 : index;
            return;
        }
        root.togglePin(entry);
    }

    function finishEdit() {
        root.editIndex = -1;
        root.scheduleFocus();
    }

    function commitRename(entry, name) {
        if (!entry) {
            root.finishEdit();
            return;
        }
        const slug = root.appimageSlug(entry);
        const nm = String(name || "").trim();
        if (slug && nm.length > 0 && nm !== entry.name) {
            appimageProc.command = ["bash", root.appimageScript, "rename", slug, nm];
            appimageProc.running = true;
        }
        root.finishEdit();
    }

    function removeAppImage(entry) {
        if (entry) {
            const slug = root.appimageSlug(entry);
            if (slug) {
                appimageProc.command = ["bash", root.appimageScript, "remove", slug];
                appimageProc.running = true;
            }
        }
        root.finishEdit();
    }

    function cancelEdit() {
        root.finishEdit();
    }

    onActiveChanged: {
        if (active) {
            query = "";
            selectedIndex = 0;
            editIndex = -1;
            root.scheduleFocus();
        }
    }
    onResultsChanged: {
        if (selectedIndex >= results.length)
            selectedIndex = 0;
        editIndex = -1;
    }
    onStyleChanged: {
        query = "";
        selectedIndex = 0;
        editIndex = -1;
        root.scheduleFocus();
    }
    onEditIndexChanged: if (editIndex >= 0) Qt.callLater(root.focusEdit);

    FileView {
        id: usageStore
        path: root.usageFile
        blockLoading: true
        atomicWrites: true
        printErrors: false
    }

    Component.onCompleted: {
        var raw = usageStore.text();
        try {
            root.usage = raw && raw.length ? JSON.parse(raw) : ({});
        } catch (e) {
            root.usage = ({});
        }
    }

    Loader {
        id: faceLoader
        anchors.fill: parent
        sourceComponent: {
            switch (root.style) {
            case "tiles": return compTiles;
            case "rail": return compRail;
            case "spotlight": return compSpotlight;
            case "console": return compConsole;
            default: return compDefault;
            }
        }
        onLoaded: root.scheduleFocus()
    }

    Component {
        id: compDefault
        LauncherDefault { host: root }
    }
    Component {
        id: compTiles
        LauncherTiles { host: root }
    }
    Component {
        id: compRail
        LauncherRail { host: root }
    }
    Component {
        id: compSpotlight
        LauncherSpotlight { host: root }
    }
    Component {
        id: compConsole
        LauncherConsole { host: root }
    }
}
