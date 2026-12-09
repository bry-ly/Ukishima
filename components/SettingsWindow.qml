import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import "../Singletons"
import "../surfaces"
import "settings"

/**
 * Reference-style settings window.
 *
 * The proportions follow macOS Sequoia System Settings (centred 66% x 80%
 * window, search-first sidebar, compact back/forward toolbar and rounded
 * section cards). GNOME Settings 47 supplies the single grouped navigation
 * list and search-first behaviour. The shell accent replaces the reference's
 * fixed teal so light/dark/dynamic palettes stay cohesive.
 *
 * Complex editors open as modal sheets over the current category rather than
 * replacing the content column: the page the user was reading stays visible,
 * the sheet carries its own heading, and dismiss returns to the same spot. This
 * follows the reference windows' sheets and keeps the flat list of seven
 * sidebar categories intact. Only Profile keeps a page of its own because it is
 * an About-style read-only view rather than an editor.
 */
Item {
    id: root

    property real s: 1
    property string screenName: ""

    property bool hostActive: false
    property bool alive: false
    visible: alive

    readonly property string pickerKey: "settings:" + screenName
    readonly property bool open: SettingsState.open && root.hostActive
    readonly property bool pickerHere: root.open && Selector.open && Selector.owner === root.pickerKey

    property string query: ""
    property string hoveredNav: ""

    property var history: ["barIsland"]
    property int historyIndex: 0
    property bool historyNav: false

    readonly property bool canBack: root.historyIndex > 0
    readonly property bool canForward: root.historyIndex < root.history.length - 1

    // ── Page catalogue ────────────────────────────────────────────────────
    //
    // Only the seven top-level entries are in the sidebar. Profile is the one
    // subpage with a page of its own; every editor is a sheet defined below and
    // leaves the page underneath intact.

    readonly property var pageDefs: [
        { id: "barIsland", label: "Bar & Island", icon: "monitor",
          keywords: "pill bar island clock time date display modules expand gap dock visualizer glyphs seconds" },
        { id: "appearance", label: "Appearance", icon: "palette",
          keywords: "theme accent colour color glass material typography font surface styles wallpaper oled" },
        { id: "motion", label: "Motion", icon: "bolt",
          keywords: "motion animation snap float bounce reduce" },
        { id: "interface", label: "Interface", icon: "scaling",
          keywords: "scale ui auto hide memory gap right click stops" },
        { id: "lock", label: "Lock Screen", icon: "lock",
          keywords: "lock hyprlock swaylock quickshell avatar wifi battery media blur" },
        { id: "dock", label: "Dock", icon: "dock",
          keywords: "dock apps pin theme motion auto hide scale gap" },
        { id: "systemSettings", label: "System", icon: "cog",
          keywords: "update profile dependencies system info kernel cpu gpu" },

        { id: "profileDetails", label: "Profile", icon: "user", parent: "systemSettings", sidebar: false,
          keywords: "profile system info host kernel gpu cpu memory disk" }
    ]

    // ── Sheet catalogue ───────────────────────────────────────────────────
    //
    // The editors keep their proven implementations. Each entry names the page
    // it belongs to so an IPC call or keybind can open the right category with
    // the sheet already over it.

    readonly property var dialogMeta: ({
        themeDetails: {
            title: "Theme & wallpaper",
            subtitle: "Palette mode, wallpaper folder and the manual hue",
            parent: "appearance"
        },
        accentEditor: {
            title: "Accent colour",
            subtitle: "Pin one accent for the whole shell",
            parent: "appearance"
        },
        fontColorEditor: {
            title: "Font colour",
            subtitle: "Recolour the primary text family",
            parent: "appearance"
        },
        fontPicker: {
            title: "UI font",
            subtitle: "Pick the family used by the shell",
            parent: "appearance",
            nested: true
        },
        rightClickDetails: {
            title: "Right-click stops",
            subtitle: "Choose the 4th and 5th surface in the walk",
            parent: "interface"
        },
        lockDetails: {
            title: "Lock screen",
            subtitle: "Method, backdrop and indicator setup",
            parent: "lock"
        },
        dockThemeDetails: {
            title: "Dock theme",
            subtitle: "Palette, glass and the manual dock hue",
            parent: "dock",
            assignPal: true,
            chromeless: true
        },
        dockApps: {
            title: "Dock apps",
            subtitle: "Search, pin and reorder applications",
            parent: "dock",
            nested: true,
            assignPal: true,
            chromeless: true
        },
        updateDetails: {
            title: "Updates",
            subtitle: "Check the release and verify dependencies",
            parent: "systemSettings"
        }
    })

    function dialogDefFor(id) {
        return root.dialogMeta[id] !== undefined ? root.dialogMeta[id] : null;
    }

    function defFor(id) {
        for (var i = 0; i < root.pageDefs.length; i++)
            if (root.pageDefs[i].id === id)
                return root.pageDefs[i];
        return null;
    }

    readonly property var currentDef: root.defFor(SettingsState.page) || root.pageDefs[0]
    readonly property string crumb: {
        if (!root.currentDef || !root.currentDef.parent)
            return "";
        var parent = root.defFor(root.currentDef.parent);
        return (parent ? parent.label + " / " : "") + root.currentDef.label;
    }
    readonly property string activeCategory: {
        var d = root.currentDef;
        while (d && d.parent) {
            var p = root.defFor(d.parent);
            if (!p)
                break;
            d = p;
        }
        return d ? d.id : "barIsland";
    }

    readonly property bool searching: String(root.query || "").trim().length > 0

    /** Sidebar categories, filtered by the query while searching. */
    readonly property var navModel: {
        var q = String(root.query || "").trim().toLowerCase();
        var out = [];
        for (var j = 0; j < root.pageDefs.length; j++) {
            var p = root.pageDefs[j];
            if (p.sidebar === false)
                continue;
            if (q.length > 0 && root.matchRank(p.label, p.keywords, q) < 0)
                continue;
            out.push({ id: p.id, label: p.label, icon: p.icon, kind: "category" });
        }
        return out;
    }

    /** Ranked search results for the content pane: rows first, then categories. */
    readonly property var resultModel: {
        var q = String(root.query || "").trim().toLowerCase();
        if (q.length === 0)
            return [];
        var hits = [];
        var entries = SettingsCatalogue.entries;
        for (var i = 0; i < entries.length; i++) {
            var e = entries[i];
            var hint = String(SettingsCatalogue.hints[e.label] || "");
            var rank = root.matchRank(e.label, hint, q);
            if (rank < 0)
                continue;
            hits.push({ id: e.page, label: e.label, icon: root.pageIcon(e.page),
                caption: e.category, row: e.label, kind: "row", rank: rank });
        }
        for (var j2 = 0; j2 < root.pageDefs.length; j2++) {
            var p = root.pageDefs[j2];
            if (p.sidebar === false)
                continue;
            var prank = root.matchRank(p.label, p.keywords, q);
            if (prank < 0)
                continue;
            hits.push({ id: p.id, label: p.label, icon: p.icon, caption: "Category", row: "", kind: "category", rank: prank });
        }
        hits.sort(function (a, b) {
            if (a.rank !== b.rank)
                return a.rank - b.rank;
            if (a.rank <= 1 && a.kind !== b.kind)
                return a.kind === "category" ? -1 : 1;
            return (a.kind === "row" ? 0 : 1) - (b.kind === "row" ? 0 : 1);
        });
        return hits;
    }

    /**
     * Match strength for a query: exact label, label prefix, word prefix,
     * then any substring in the label or the extra keywords/hints. Lower is
     * a better match; -1 is no match.
     */
    function matchRank(label, extra, q) {
        var l = String(label || "").toLowerCase();
        var x = String(extra || "").toLowerCase();
        if (l === q)
            return 0;
        if (l.indexOf(q) === 0)
            return 1;
        var words = l.split(/[^a-z0-9]+/);
        for (var i = 0; i < words.length; i++)
            if (words[i].length > 0 && words[i].indexOf(q) === 0)
                return 2;
        if (l.indexOf(q) >= 0 || x.indexOf(q) >= 0)
            return 3;
        return -1;
    }

    function pageIcon(id) {
        for (var i = 0; i < root.pageDefs.length; i++)
            if (root.pageDefs[i].id === id)
                return root.pageDefs[i].icon;
        return "search";
    }

    function validPage(id) {
        return root.defFor(id) !== null || root.isDialogPage(id);
    }

    function isDialogPage(id) {
        return root.dialogDefFor(id) !== null;
    }

    function normalizePage(id) {
        var map = {
            display: "barIsland", modules: "barIsland",
            appearance: "appearance", appcat: "appearance",
            theme: "themeDetails", accent: "accentEditor", glass: "appearance",
            fontcolor: "fontColorEditor", interface: "interface",
            rightclick: "rightClickDetails", fontpicker: "fontPicker",
            locksettings: "lockDetails", update: "updateDetails", profile: "profileDetails",
            surfacestyles: "appearance",
            dockBehavior: "dock", dockAppearance: "dockThemeDetails",
            dockApps: "dockApps", dockMotion: "dock", dockSettings: "dock",
            system: "systemSettings"
        };
        var out = map[id] !== undefined ? map[id] : id;
        return root.validPage(out) ? out : "barIsland";
    }

    readonly property bool dialogOpen: SettingsState.dialog.length > 0

    /** Sidebar keyboard cursor, separate from the active category. */
    property int navCursor: -1
    /** Query waiting to focus its first matching row once a page loads. */
    property string pendingFocusQuery: ""
    /** Page that query belongs to, so it never fires on the wrong page. */
    property string pendingFocusPage: ""

    function navSyncCursor() {
        if (root.navCursor >= 0 && root.navCursor < root.navModel.length)
            return;
        root.navCursor = -1;
        for (var i = 0; i < root.navModel.length; i++) {
            if (root.navModel[i].id === root.activeCategory) {
                root.navCursor = i;
                return;
            }
        }
        if (root.navModel.length > 0)
            root.navCursor = 0;
    }

    function navMove(dir) {
        if (root.navModel.length === 0)
            return;
        root.navSyncCursor();
        root.navCursor = Math.max(0, Math.min(root.navModel.length - 1, root.navCursor + dir));
        navList.positionViewAtIndex(root.navCursor, ListView.Contain);
    }

    function navActivate() {
        if (root.navCursor >= 0 && root.navCursor < root.navModel.length)
            root.pickResult(root.navModel[root.navCursor]);
    }

    /** After a search-driven page load, put the cursor on the first row whose
     *  label or caption matches the query and scroll it into view. */
    function applyPendingRowFocus() {
        if (root.pendingFocusQuery.length === 0)
            return;
        if (!pageLoader.item || SettingsState.page !== root.pendingFocusPage)
            return;
        var q = root.pendingFocusQuery.toLowerCase();
        root.pendingFocusQuery = "";
        root.pendingFocusPage = "";
        var page = pageLoader.item;
        if (!page.rows)
            return;
        for (var i = 0; i < page.rows.length; i++) {
            var r = page.rows[i];
            var label = String(r.item.label || "").toLowerCase();
            var sub = String(r.item.sub || "").toLowerCase();
            if (label.indexOf(q) < 0 && sub.indexOf(q) < 0)
                continue;
            page.nav.kbIndex = i;
            page.nav.focusRowItem = r.item;
            var rowY = r.item.mapToItem(pageHost, 0, 0).y;
            var rowH = r.item.height;
            var top = pageScroll.contentY;
            var bottom = pageScroll.contentY + pageScroll.height - 16 * root.s;
            if (rowY < top || rowY + rowH > bottom) {
                var targetY = Math.max(0, Math.min(
                    pageScroll.contentHeight - pageScroll.height,
                    rowY - 72 * root.s));
                Qt.callLater(function () { pageScroll.contentY = targetY; });
            }
            pageFocus.forceActiveFocus();
            return;
        }
    }

    /** Activate one search result: open its page, then land on the row. */
    function pickResult(entry) {
        if (!entry)
            return;
        root.pendingFocusQuery = String(entry.row || "");
        root.pendingFocusPage = String(entry.id || "");
        root.pickCategory(entry.id);
    }

    // ── Geometry ──────────────────────────────────────────────────────────

    readonly property real cardW: root.width > 0
        ? Math.max(620 * root.s, Math.min(1080 * root.s, root.width - 80 * root.s))
        : 1080 * root.s
    readonly property real cardH: root.height > 0
        ? Math.min(root.height - 80 * root.s,
            Math.max(460 * root.s, Math.min(720 * root.s, root.height - 160 * root.s)))
        : 720 * root.s
    readonly property real sidebarW: Math.max(208 * root.s, Math.min(236 * root.s, root.cardW * 0.24))
    readonly property real toolbarH: 48 * root.s
    readonly property real pagePad: 32 * root.s
    readonly property real pageMaxW: 780 * root.s
    readonly property real pageScale: root.s
    readonly property real pageTopPad: 16 * root.s
    readonly property real pageBottomPad: 30 * root.s
    readonly property real pageW: Math.max(0, Math.min(root.pageMaxW,
        root.cardW - root.sidebarW - 1 - 2 * root.pagePad))

    // ── Page components ───────────────────────────────────────────────────

    Component {
        id: compBarIsland
        BarIslandPage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    Component {
        id: compAppearance
        AppearancePage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    Component {
        id: compMotion
        MotionPage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    Component {
        id: compInterface
        InterfacePage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    Component {
        id: compLock
        LockPage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    Component {
        id: compDock
        DockPage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    Component {
        id: compSystem
        SystemPage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    Component {
        id: compThemeSheet
        ThemeSurface {}
    }

    Component {
        id: compAccentSheet
        AccentSurface {}
    }

    Component {
        id: compFontColorSheet
        FontColorSurface {}
    }

    Component {
        id: compFontPickerSheet
        FontPicker { listMaxHeight: 360 }
    }

    Component {
        id: compRightClickSheet
        RightClickSurface {}
    }

    Component {
        id: compLockSheet
        LockSettings {}
    }

    Component {
        id: compDockThemeSheet
        DockAppearance {}
    }

    Component {
        id: compDockAppsSheet
        DockApps { listMaxHeight: 320 }
    }

    Component {
        id: compUpdateSheet
        UpdateSurface {}
    }

    Component {
        id: compProfileDetails
        ProfilePage {
            s: root.pageScale
            active: true
            onRequestPage: (page) => root.goPage(page)
            onRequestClose: SettingsState.hide()
        }
    }

    readonly property var pageComponents: ({
        barIsland: compBarIsland,
        appearance: compAppearance,
        motion: compMotion,
        interface: compInterface,
        lock: compLock,
        dock: compDock,
        systemSettings: compSystem,
        profileDetails: compProfileDetails
    })

    readonly property var dialogComponents: ({
        themeDetails: compThemeSheet,
        accentEditor: compAccentSheet,
        fontColorEditor: compFontColorSheet,
        fontPicker: compFontPickerSheet,
        rightClickDetails: compRightClickSheet,
        lockDetails: compLockSheet,
        dockThemeDetails: compDockThemeSheet,
        dockApps: compDockAppsSheet,
        updateDetails: compUpdateSheet
    })

    // ── Navigation / history ──────────────────────────────────────────────

    function takeFocus() {
        if (!root.alive || !root.open)
            return;
        if (root.dialogOpen)
            settingsDialog.takeFocus();
        else
            searchField.forceActiveFocus();
    }

    function openDialog(id) {
        if (!root.dialogDefFor(id))
            return;
        if (Selector.open)
            Selector.close();
        // A sheet is modal over the window, not a page switch: opening Lock
        // settings from Profile's "Edit avatar" must leave Profile behind the
        // sheet so dismissing it returns there. IPC and keybind ids still land
        // on the category page because the window resolves those in
        // initHistory/onPageChanged before raising the sheet.
        SettingsState.openDialog(id);
        Qt.callLater(root.takeFocus);
    }

    function dismissDialog() {
        SettingsState.closeDialog();
        Qt.callLater(root.takeFocus);
    }

    function resetQuery() {
        root.query = "";
        if (searchField.text.length > 0)
            searchField.text = "";
    }

    function pushHistory(page) {
        var h = root.history.slice(0, root.historyIndex + 1);
        if (h.length === 0 || h[h.length - 1] !== page)
            h.push(page);
        root.history = h;
        root.historyIndex = h.length - 1;
    }

    function initHistory() {
        var target = root.normalizePage(SettingsState.page);
        var def = root.dialogDefFor(target);
        var dialog = def ? target : "";
        if (def)
            target = def.parent || root.activeCategory;
        if (target !== SettingsState.page)
            SettingsState.page = target;
        if (dialog.length > 0)
            SettingsState.openDialog(dialog);
        else if (SettingsState.dialog.length > 0 && !root.dialogDefFor(SettingsState.dialog))
            SettingsState.closeDialog();
        if (root.history.length === 0 || !root.validPage(root.history[root.historyIndex])) {
            root.history = [target];
            root.historyIndex = 0;
        } else if (root.history[root.historyIndex] !== target) {
            root.pushHistory(target);
        }
    }

    function goPage(page) {
        var next = root.normalizePage(page);
        if (root.dialogDefFor(next)) {
            root.openDialog(next);
            return;
        }
        if (next === SettingsState.page)
            return;
        SettingsState.navigate(next);
    }

    function goBack() {
        if (!root.canBack)
            return;
        var target = root.history[root.historyIndex - 1];
        root.historyIndex--;
        root.historyNav = target !== SettingsState.page;
        SettingsState.navigate(target);
    }

    function goForward() {
        if (!root.canForward)
            return;
        var target = root.history[root.historyIndex + 1];
        root.historyIndex++;
        root.historyNav = target !== SettingsState.page;
        SettingsState.navigate(target);
    }

    function openSurfacePage(name) {
        var map = {
            appearance: "appearance", appcat: "appearance",
            display: "barIsland", modules: "barIsland",
            theme: "themeDetails", accent: "accentEditor", glass: "appearance",
            fontcolor: "fontColorEditor", interface: "interface",
            rightclick: "rightClickDetails", fontpicker: "fontPicker",
            locksettings: "lockDetails", update: "updateDetails", profile: "profileDetails",
            surfacestyles: "appearance",
            dockSettings: "dock", dockBehavior: "dock",
            dockAppearance: "dockThemeDetails", dockApps: "dockApps", dockMotion: "dock"
        };
        var page = map[name] !== undefined ? map[name] : name;
        if (root.isDialogPage(page)) {
            root.openDialog(page);
            return;
        }
        if (root.validPage(page)) {
            root.dismissDialog();
            root.goPage(page);
            return;
        }
        root.dismissDialog();
        root.goBack();
    }

    function pickCategory(id) {
        root.resetQuery();
        root.dismissDialog();
        root.goPage(id);
        pageFocus.forceActiveFocus();
        Qt.callLater(root.applyPendingRowFocus);
    }

    function revealCategory() {
        for (var i = 0; i < root.navModel.length; i++) {
            if (root.navModel[i].id === root.activeCategory) {
                navList.positionViewAtIndex(i, ListView.Contain);
                return;
            }
        }
    }

    function categoryVisible() {
        for (var i = 0; i < root.navModel.length; i++)
            if (root.navModel[i].id === root.activeCategory)
                return true;
        return false;
    }

    function clearSearch() {
        root.resetQuery();
        searchField.forceActiveFocus();
    }

    function activateSearch() {
        if (root.resultModel.length === 0)
            return;
        root.pickResult(root.resultModel[0]);
    }

    /** Keyboard cursor inside the content search results. */
    property int entryCursor: -1

    function entryMove(dir) {
        if (root.resultModel.length === 0)
            return;
        root.entryCursor = Math.max(0, Math.min(root.resultModel.length - 1,
            (root.entryCursor < 0 ? 0 : root.entryCursor + dir)));
        resultList.positionViewAtIndex(root.entryCursor, ListView.Contain);
    }

    function entryActivate() {
        if (root.entryCursor >= 0 && root.entryCursor < root.resultModel.length)
            root.pickResult(root.resultModel[root.entryCursor]);
        else if (root.resultModel.length > 0)
            root.pickResult(root.resultModel[0]);
    }

    /** One-line hint under the content: keyboard help, or the focused row's
     *  explanation when it would not fit in the row itself. */
    readonly property string helpText: {
        if (root.searching)
            return "Up/Down results \u00b7 Enter open \u00b7 Esc clear";
        var page = pageLoader.item;
        if (page && page.focusRowItem) {
            var focused = page.focusRowItem;
            var sub = String(focused.sub || "");
            if (sub.length > 48 || focused.captionOnFocus === true)
                return sub;
        }
        return "Up/Down move \u00b7 Left/Right adjust \u00b7 Enter open \u00b7 / search \u00b7 Esc close";
    }

    function pageMove(dir) {
        var page = pageLoader.item;
        if (!page || typeof page.kbMove !== "function")
            return false;
        page.kbMove(dir);
        return true;
    }

    function pageAdjust(dir) {
        var page = pageLoader.item;
        if (!page || typeof page.kbAdjust !== "function")
            return false;
        page.kbAdjust(dir);
        return true;
    }

    function pageActivate() {
        var page = pageLoader.item;
        if (!page || typeof page.kbActivate !== "function")
            return false;
        page.kbActivate();
        return true;
    }

    // ── Open / close lifecycle ────────────────────────────────────────────

    Component.onCompleted: {
        if (root.open) {
            root.alive = true;
            root.initHistory();
            Qt.callLater(root.takeFocus);
            Qt.callLater(root.revealCategory);
        }
    }

    onAliveChanged: if (root.alive) Qt.callLater(root.takeFocus)

    onOpenChanged: {
        if (root.open) {
            root.alive = true;
            closeTimer.stop();
            root.resetQuery();
            root.hoveredNav = "";
            pageScroll.contentY = 0;
            root.initHistory();
            if (Selector.open)
                Selector.close();
            Qt.callLater(root.takeFocus);
            Qt.callLater(root.revealCategory);
        } else if (root.alive) {
            if (Selector.open)
                Selector.close();
            SettingsState.closeDialog();
            closeTimer.restart();
        }
    }

    Connections {
        target: SettingsState

        function onPageChanged() {
            var requested = root.normalizePage(SettingsState.page);
            var def = root.dialogDefFor(requested);
            if (def) {
                // IPC and legacy surface names still point at an editor id:
                // put the window on its category, then raise the sheet over it.
                SettingsState.page = def.parent || root.activeCategory;
                SettingsState.openDialog(requested);
                return;
            }
            var page = requested;
            if (page !== SettingsState.page) {
                SettingsState.page = page;
                return;
            }
            if (root.historyNav)
                root.historyNav = false;
            else if (root.history.length === 0 || root.history[root.historyIndex] !== page)
                root.pushHistory(page);
            pageScroll.contentY = 0;
            if (!root.categoryVisible())
                root.resetQuery();
            Qt.callLater(root.revealCategory);
        }
    }

    Connections {
        target: root
        function onQueryChanged() { Qt.callLater(root.revealCategory); }
        function onNavModelChanged() { Qt.callLater(root.revealCategory); }
        function onResultModelChanged() { root.entryCursor = -1; }
        function onDialogOpenChanged() { if (root.dialogOpen) root.hoveredNav = ""; }
    }

    Timer {
        id: closeTimer
        interval: Motion.glide + 20
        onTriggered: root.alive = false
    }

    // ── Backdrop ──────────────────────────────────────────────────────────

    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Theme.scrimWindow
        opacity: root.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: Motion.glide; easing.type: Easing.OutCubic }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: SettingsState.hide()
        }
    }

    // ── Card ──────────────────────────────────────────────────────────────

    Item {
        id: card

        readonly property real radius: 28 * root.s

        anchors.centerIn: parent
        width: root.cardW
        height: root.cardH
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.975
        z: 1

        transform: Translate {
            y: root.open ? 0 : 12 * root.s
            Behavior on y {
                NumberAnimation { duration: Motion.glide; easing.type: Easing.OutCubic }
            }
        }

        Behavior on opacity {
            NumberAnimation { duration: Motion.glide; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: Motion.glide; easing.type: Easing.OutCubic }
        }

        LiquidGlass {
            anchors.fill: parent
            radius: card.radius
            style: "clear"
            materialOpacity: 0.94
            legacyOpacity: 1
            accent: 0.045
            veil: 0.08
            borderColor: Theme.border
            visible: root.open || root.alive
            layer.enabled: root.open || root.alive
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Theme.shadow
                shadowBlur: 0.95
                shadowVerticalOffset: 24 * root.s
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: pageFocus.forceActiveFocus()
        }

        // ── Sidebar ───────────────────────────────────────────────────────

        Item {
            id: sidebar
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            width: root.sidebarW

            Rectangle {
                anchors.fill: parent
                topLeftRadius: card.radius
                bottomLeftRadius: card.radius
                color: Qt.alpha(Theme.cream, 0.02)
            }

            Item {
                id: searchBox
                anchors.top: parent.top
                anchors.topMargin: 22 * root.s
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 20 * root.s
                anchors.rightMargin: 20 * root.s
                height: 40 * root.s

                Rectangle {
                    anchors.fill: parent
                    radius: 10 * root.s
                    color: searchField.activeFocus ? Theme.frameBg : Qt.alpha(Theme.cream, 0.035)
                    border.width: 1
                    border.color: searchField.activeFocus
                        ? Qt.alpha(Theme.vermLit, 0.42)
                        : Theme.hairSoft
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                }

                GlyphIcon {
                    id: searchIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 13 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    width: 15 * root.s
                    height: width
                    name: "search"
                    color: searchField.activeFocus ? Theme.cream : Theme.iconDim
                    stroke: 1.7
                }

                TextField {
                    id: searchField
                    anchors.left: searchIcon.right
                    anchors.leftMargin: 9 * root.s
                    anchors.right: parent.right
                    anchors.rightMargin: 34 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    background: null
                    padding: 0
                    color: Theme.cream
                    placeholderText: "Search Settings"
                    placeholderTextColor: Theme.caption
                    font.family: Theme.font
                    font.pixelSize: 13 * root.s
                    selectByMouse: true
                    selectionColor: Theme.vermLit

                    Accessible.name: "Search Settings"

                    onTextChanged: root.query = text

                    Keys.onDownPressed: (e) => {
                        if (root.searching && root.resultModel.length > 0) {
                            resultList.forceActiveFocus();
                            root.entryCursor = 0;
                        } else {
                            pageFocus.forceActiveFocus();
                            root.pageMove(1);
                        }
                        e.accepted = true;
                    }

                    Keys.onEscapePressed: (e) => {
                        if (searchField.text.length > 0) {
                            root.resetQuery();
                        } else {
                            pageFocus.forceActiveFocus();
                        }
                        e.accepted = true;
                    }

                    Keys.onPressed: (e) => {
                        if (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier)) {
                            root.goBack();
                            e.accepted = true;
                        } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
                            root.goForward();
                            e.accepted = true;
                        }
                    }

                    onAccepted: root.activateSearch()
                }

                Rectangle {
                    visible: searchField.text.length === 0 && !searchField.activeFocus
                    anchors.right: parent.right
                    anchors.rightMargin: 8 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    width: 19 * root.s
                    height: 19 * root.s
                    radius: 6 * root.s
                    color: Theme.frameBg
                    border.width: 1
                    border.color: Theme.hairSoft

                    Text {
                        anchors.centerIn: parent
                        text: "/"
                        color: Theme.subtle
                        font.family: Theme.font
                        font.pixelSize: 10.5 * root.s
                        font.weight: Font.DemiBold
                    }
                }

                Item {
                    visible: searchField.text.length > 0
                    anchors.right: parent.right
                    anchors.rightMargin: 8 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24 * root.s
                    height: 24 * root.s

                    GlyphIcon {
                        anchors.centerIn: parent
                        width: 13 * root.s
                        height: width
                        name: "close"
                        color: clearArea.containsMouse ? Theme.cream : Theme.iconDim
                        stroke: 1.9
                    }

                    MouseArea {
                        id: clearArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.Button
                        Accessible.name: "Clear search"
                        Accessible.onPressAction: root.clearSearch()
                        onClicked: root.clearSearch()
                    }
                }
            }

            ListView {
                id: navList
                anchors.top: searchBox.bottom
                anchors.topMargin: 18 * root.s
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 14 * root.s
                anchors.rightMargin: 14 * root.s
                anchors.bottom: sideFoot.top
                anchors.bottomMargin: 10 * root.s
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.navModel
                spacing: 4 * root.s
                activeFocusOnTab: true
                opacity: root.searching ? 0.72 : 1
                Behavior on opacity { NumberAnimation { duration: Motion.fast } }

                Accessible.role: Accessible.List
                Accessible.name: "Settings categories"

                Keys.onUpPressed: (e) => { root.navMove(-1); e.accepted = true }
                Keys.onDownPressed: (e) => { root.navMove(1); e.accepted = true }
                Keys.onReturnPressed: (e) => { root.navActivate(); e.accepted = true }
                Keys.onEnterPressed: (e) => { root.navActivate(); e.accepted = true }
                Keys.onEscapePressed: (e) => { searchField.forceActiveFocus(); e.accepted = true }
                Keys.onPressed: (e) => {
                    if (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier)) {
                        root.goBack();
                        e.accepted = true;
                    } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
                        root.goForward();
                        e.accepted = true;
                    }
                }

                onActiveFocusChanged: if (activeFocus) root.navSyncCursor()
                onContentYChanged: root.hoveredNav = ""
                onModelChanged: {
                    root.hoveredNav = "";
                    root.navCursor = -1;
                }

                HoverHandler {
                    onHoveredChanged: if (!hovered) root.hoveredNav = ""
                }

                delegate: Item {
                    id: navRow

                    required property int index
                    required property var modelData

                    readonly property bool active: navRow.modelData.kind === "category"
                        && root.activeCategory === navRow.modelData.id
                    readonly property bool focused: navList.activeFocus && root.navCursor === navRow.index

                    width: ListView.view.width
                    height: 40 * root.s

                    Rectangle {
                        id: navBg
                        anchors.fill: parent
                        radius: 11 * root.s
                        color: navRow.active
                            ? Qt.alpha(Theme.vermLit, 0.16)
                            : (root.hoveredNav === navRow.modelData.id ? Theme.frameBg : "transparent")
                        border.width: navRow.focused ? 1.5 : 0
                        border.color: Theme.focusRing
                        Behavior on color { ColorAnimation { duration: Motion.fast } }
                    }

                    Rectangle {
                        visible: navRow.active
                        anchors.left: parent.left
                        anchors.leftMargin: 3 * root.s
                        anchors.verticalCenter: parent.verticalCenter
                        width: 2 * root.s
                        height: 18 * root.s
                        radius: 1
                        color: Theme.vermLit
                    }

                    Rectangle {
                        id: iconTile
                        x: 10 * root.s
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30 * root.s
                        height: 30 * root.s
                        radius: 9 * root.s
                        color: navRow.active
                            ? Qt.alpha(Theme.vermLit, 0.18)
                            : Qt.alpha(Theme.cream, 0.04)
                        Behavior on color { ColorAnimation { duration: Motion.fast } }
                    }

                    GlyphIcon {
                        anchors.centerIn: iconTile
                        width: 18 * root.s
                        height: width
                        name: navRow.modelData.icon
                        color: navRow.active ? Theme.cream : Theme.iconDim
                        stroke: 1.7
                    }

                    Column {
                        anchors.left: iconTile.right
                        anchors.leftMargin: 12 * root.s
                        anchors.right: parent.right
                        anchors.rightMargin: 14 * root.s
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1 * root.s

                        Text {
                            width: parent.width
                            text: navRow.modelData.label
                            color: navRow.active ? Theme.cream : Theme.subtle
                            font.family: Theme.font
                            font.pixelSize: 13.5 * root.s
                            font.weight: navRow.active ? Font.DemiBold : Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            visible: String(navRow.modelData.caption || "").length > 0
                            text: String(navRow.modelData.caption || "")
                            color: Theme.caption
                            font.family: Theme.font
                            font.pixelSize: 10.5 * root.s
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.ListItem
                        Accessible.name: navRow.modelData.label
                        Accessible.selected: navRow.active
                        Accessible.onPressAction: root.pickResult(navRow.modelData)
                        onEntered: root.hoveredNav = navRow.modelData.id
                        onExited: if (root.hoveredNav === navRow.modelData.id) root.hoveredNav = ""
                        onClicked: root.pickResult(navRow.modelData)
                    }
                }
            }

            WheelScroller {
                anchors.fill: navList
                s: root.s
                flick: navList
            }

            ScrollRail {
                anchors.top: navList.top
                anchors.bottom: navList.bottom
                anchors.right: parent.right
                anchors.rightMargin: 5 * root.s
                s: root.s
                flick: navList
                ink: Theme.cream
            }

            Text {
                anchors.centerIn: navList
                visible: root.navModel.length === 0
                width: navList.width - 20 * root.s
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.searching ? "No categories match" : "No settings found"
                color: Theme.caption
                font.family: Theme.font
                font.pixelSize: 12 * root.s
            }

            Item {
                id: sideFoot
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 18 * root.s
                anchors.rightMargin: 18 * root.s
                anchors.bottomMargin: 14 * root.s
                height: 20 * root.s

                Item {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28 * root.s
                    height: 18 * root.s

                    Rectangle {
                        anchors.fill: parent
                        radius: 6 * root.s
                        color: Theme.frameBg
                        border.width: 1
                        border.color: Theme.hairSoft
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "esc"
                        color: Theme.caption
                        font.family: Theme.font
                        font.pixelSize: 9 * root.s
                        font.weight: Font.DemiBold
                        font.capitalization: Font.AllUppercase
                        font.letterSpacing: 0.4 * root.s
                    }
                }
            }
        }

        Rectangle {
            id: divider
            x: root.sidebarW
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: Theme.hairSoft
        }

        // ── Content ───────────────────────────────────────────────────────

        FocusScope {
            id: pageFocus

            anchors.left: divider.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            focus: root.open && !root.dialogOpen
            enabled: !root.dialogOpen

            Keys.onEscapePressed: (e) => {
                if (root.dialogOpen) {
                    root.dismissDialog();
                } else if (Selector.open) {
                    Selector.close();
                } else if (root.searching) {
                    root.clearSearch();
                } else if (root.currentDef.parent) {
                    root.goBack();
                } else {
                    SettingsState.hide();
                }
                e.accepted = true;
            }
            Keys.onUpPressed: (e) => { if (root.pageMove(-1)) e.accepted = true; }
            Keys.onDownPressed: (e) => { if (root.pageMove(1)) e.accepted = true; }
            Keys.onLeftPressed: (e) => { if (root.pageAdjust(-1)) e.accepted = true; }
            Keys.onRightPressed: (e) => { if (root.pageAdjust(1)) e.accepted = true; }
            Keys.onReturnPressed: (e) => { if (root.pageActivate()) e.accepted = true; }
            Keys.onEnterPressed: (e) => { if (root.pageActivate()) e.accepted = true; }
            Keys.onSpacePressed: (e) => { if (root.pageActivate()) e.accepted = true; }

            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Slash && !searchField.activeFocus && e.text === "/") {
                    searchField.forceActiveFocus();
                    e.accepted = true;
                } else if (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier)) {
                    root.goBack();
                    e.accepted = true;
                } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
                    root.goForward();
                    e.accepted = true;
                }
            }

            /**
             * The scope's focus child. Without it the FocusScope restores the
             * last focused child, which is the toolbar's Close button: after
             * arrowing to a row, Enter would close the window instead of
             * activating the row. Row keys are handled by pageFocus above, so
             * they still receive events bubbled from here.
             */
            Item {
                id: pageKeys
                anchors.fill: parent
                focus: true
            }

            Item {
                id: toolbar
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: root.toolbarH

                SettingsToolButton {
                    s: root.s
                    icon: "chevron-left"
                    label: "Back"
                    anchors.left: parent.left
                    anchors.leftMargin: 20 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: root.canBack
                    onTriggered: root.goBack()
                }

                SettingsToolButton {
                    s: root.s
                    icon: "chevron-right"
                    label: "Forward"
                    anchors.left: parent.left
                    anchors.leftMargin: 58 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: root.canForward
                    onTriggered: root.goForward()
                }

                SettingsToolButton {
                    id: closeButton
                    s: root.s
                    icon: "close"
                    label: "Close"
                    anchors.right: parent.right
                    anchors.rightMargin: 22 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    onTriggered: SettingsState.hide()
                }
            }

            Item {
                id: pageArea
                anchors.top: toolbar.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: helpLine.top
                clip: true

                Flickable {
                    id: pageScroll
                    anchors.fill: parent
                    visible: !root.searching
                    contentWidth: width
                    contentHeight: Math.max(height, pageHost.y + pageHost.height + root.pageBottomPad)
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    interactive: contentHeight > height

                    Item {
                        id: pageHost
                        width: root.pageW
                        height: pageLoader.item ? pageLoader.item.implicitHeight : 0
                        x: (pageScroll.width - width) / 2
                        y: root.pageTopPad
                        opacity: 0

                        transform: Translate {
                            id: pageShift
                            y: 0
                        }

                        Loader {
                            id: pageLoader
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: parent.height
                            active: root.alive
                            sourceComponent: root.pageComponents[SettingsState.page] !== undefined
                                ? root.pageComponents[SettingsState.page]
                                : compBarIsland

                            onLoaded: {
                                pageHost.opacity = 0;
                                pageShift.y = 8 * root.s;
                                pageEnter.start();
                                root.applyPendingRowFocus();
                            }
                        }
                    }
                }

                ParallelAnimation {
                    id: pageEnter
                    NumberAnimation {
                        target: pageHost
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: Motion.fast
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: pageShift
                        property: "y"
                        from: 8 * root.s
                        to: 0
                        duration: Motion.fast
                        easing.type: Easing.OutCubic
                    }
                }

                WheelScroller {
                    anchors.fill: parent
                    visible: !root.searching
                    s: root.s
                    flick: pageScroll
                }

                ScrollRail {
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    anchors.rightMargin: 8 * root.s
                    anchors.topMargin: 10 * root.s
                    anchors.bottomMargin: 10 * root.s
                    visible: !root.searching
                    s: root.s
                    flick: pageScroll
                    ink: Theme.cream
                }
                ListView {
                    id: resultList

                    anchors.fill: parent
                    anchors.topMargin: 8 * root.s
                    anchors.bottomMargin: 8 * root.s
                    visible: root.searching
                    z: 5
                    clip: true
                    model: root.resultModel
                    spacing: 2 * root.s
                    boundsBehavior: Flickable.StopAtBounds

                    Keys.onUpPressed: (e) => { root.entryMove(-1); e.accepted = true }
                    Keys.onDownPressed: (e) => { root.entryMove(1); e.accepted = true }
                    Keys.onReturnPressed: (e) => { root.entryActivate(); e.accepted = true }
                    Keys.onEnterPressed: (e) => { root.entryActivate(); e.accepted = true }
                    Keys.onEscapePressed: (e) => { root.clearSearch(); e.accepted = true }
                    Keys.onPressed: (e) => {
                        if (e.key === Qt.Key_Backspace) {
                            searchField.forceActiveFocus();
                            e.accepted = true;
                        } else if (e.text.length > 0 && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
                            searchField.forceActiveFocus();
                            searchField.text += e.text;
                            e.accepted = true;
                        } else if (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier)) {
                            root.goBack();
                            e.accepted = true;
                        } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
                            root.goForward();
                            e.accepted = true;
                        }
                    }

                    delegate: Item {
                        id: resultRow

                        required property int index
                        required property var modelData

                        readonly property bool cursorHere: resultList.activeFocus && root.entryCursor === index

                        width: ListView.view.width
                        height: 52 * root.s

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 4 * root.s
                            radius: 10 * root.s
                            color: resultRow.cursorHere
                                ? Qt.alpha(Theme.vermLit, 0.14)
                                : (resultHover.hovered ? Theme.frameBg : "transparent")
                            border.width: resultRow.cursorHere ? 1.5 : 0
                            border.color: Theme.focusRing
                        }

                        GlyphIcon {
                            anchors.left: parent.left
                            anchors.leftMargin: 20 * root.s
                            anchors.verticalCenter: parent.verticalCenter
                            width: 17 * root.s
                            height: width
                            name: String(resultRow.modelData.icon || "search")
                            color: resultRow.cursorHere ? Theme.cream : Theme.iconDim
                            stroke: 1.7
                        }

                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 50 * root.s
                            anchors.right: parent.right
                            anchors.rightMargin: 20 * root.s
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2 * root.s

                            Text {
                                width: parent.width
                                text: String(resultRow.modelData.label)
                                color: Theme.cream
                                font.family: Theme.font
                                font.pixelSize: 13 * root.s
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                text: String(resultRow.modelData.caption || "")
                                color: Theme.caption
                                font.family: Theme.font
                                font.pixelSize: 10.5 * root.s
                                elide: Text.ElideRight
                            }
                        }

                        HoverHandler {
                            id: resultHover
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            Accessible.role: Accessible.ListItem
                            Accessible.name: String(resultRow.modelData.label)
                            Accessible.description: String(resultRow.modelData.caption || "")
                            Accessible.onPressAction: root.pickResult(resultRow.modelData)
                            onClicked: root.pickResult(resultRow.modelData)
                        }
                    }
                }

                Item {
                    anchors.centerIn: parent
                    width: Math.min(360 * root.s, parent.width - 80 * root.s)
                    height: emptyCol.implicitHeight
                    visible: root.searching && root.resultModel.length === 0

                    Column {
                        id: emptyCol
                        anchors.centerIn: parent
                        width: parent.width
                        spacing: 10 * root.s

                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            text: "No settings match \u201c" + root.query + "\u201d"
                            color: Theme.caption
                            font.family: Theme.font
                            font.pixelSize: 13 * root.s
                        }

                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: clearLabel.implicitWidth + 22 * root.s
                            height: 26 * root.s
                            activeFocusOnTab: true

                            Accessible.role: Accessible.Button
                            Accessible.name: "Clear search"
                            Accessible.onPressAction: root.clearSearch()

                            Keys.onReturnPressed: root.clearSearch()
                            Keys.onEnterPressed: root.clearSearch()
                            Keys.onSpacePressed: root.clearSearch()

                            Rectangle {
                                anchors.fill: parent
                                radius: 7 * root.s
                                color: clearArea.containsMouse ? Theme.frameBg : "transparent"
                                border.width: parent.activeFocus ? 1.5 : 1
                                border.color: parent.activeFocus ? Theme.focusRing : Theme.hairSoft
                            }

                            Text {
                                id: clearLabel
                                anchors.centerIn: parent
                                text: "Clear search"
                                color: Theme.subtle
                                font.family: Theme.font
                                font.pixelSize: 11.5 * root.s
                            }

                            MouseArea {
                                id: emptyClearArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.clearSearch()
                            }
                        }
                    }
                }
            }

            Item {
                id: helpLine

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 24 * root.s

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 24 * root.s
                    anchors.right: parent.right
                    anchors.rightMargin: 24 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.helpText
                    color: Theme.caption
                    font.family: Theme.font
                    font.pixelSize: 10.5 * root.s
                    elide: Text.ElideRight
                }
            }
        }

        SettingsDialog {
            id: settingsDialog

            s: root.s
            cornerRadius: card.radius
            open: root.open && root.dialogOpen
            dialogId: SettingsState.dialog
            meta: root.dialogMeta
            components: root.dialogComponents
            onClosed: root.dismissDialog()
            onRequestPage: (page) => root.openSurfacePage(page)
        }
    }

    // ── Centred picker, hosted by this window ─────────────────────────────

    FocusScope {
        id: pickerFocus

        anchors.fill: parent
        z: 1000
        focus: root.pickerHere

        Keys.onEscapePressed: Selector.close()
        Keys.onUpPressed: (e) => { Selector.move(-1); e.accepted = true; }
        Keys.onDownPressed: (e) => { Selector.move(1); e.accepted = true; }
        Keys.onLeftPressed: (e) => { Selector.move(-1); e.accepted = true; }
        Keys.onRightPressed: (e) => { Selector.move(1); e.accepted = true; }
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                if (!e.isAutoRepeat)
                    Selector.activate();
                e.accepted = true;
            }
        }

        StopSelector {
            anchors.fill: parent
            s: root.s
            active: root.pickerHere
        }
    }

    onPickerHereChanged: {
        if (root.pickerHere)
            pickerFocus.forceActiveFocus();
        else
            Qt.callLater(root.takeFocus);
    }

    onScreenNameChanged: {
        if (Selector.open && Selector.owner !== root.pickerKey)
            Selector.close();
    }
}
