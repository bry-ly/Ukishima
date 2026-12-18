pragma ComponentBehavior: Bound

import QtQuick

QtObject {
    id: root

    property bool active: true

    property var rows: []

    property Item focusRowItem: null

    property int kbIndex: -1

    signal requestSurface(string name)

    onActiveChanged: if (!active) {
        root.closeMenus(null);
        root.clear();
    }

    onRowsChanged: {
        if (root.kbIndex >= root.rows.length
            || (root.focusRowItem !== null && root.rowIndexOf(root.focusRowItem) < 0))
            root.clear();
    }

    function clear() {
        root.focusRowItem = null;
        root.kbIndex = -1;
    }

    function rowIndexOf(item) {
        for (var i = 0; i < root.rows.length; i++)
            if (root.rows[i].item === item)
                return i;
        return -1;
    }

    function segCycle(r, dir) {
        var n = r.vals.length;
        var i = r.vals.indexOf(r.get());
        r.set(r.vals[(((i < 0 ? 0 : i) + dir) % n + n) % n]);
    }

    function rowVisible(r) {
        return !!r && r.item !== undefined && r.item !== null && r.item.visible !== false;
    }

    function firstVisibleIndex() {
        for (var i = 0; i < root.rows.length; i++)
            if (root.rowVisible(root.rows[i]))
                return i;
        return -1;
    }

    function kbMove(dir) {
        if (!root.rows.length)
            return;
        if (root.kbIndex < 0) {
            var first = root.firstVisibleIndex();
            if (first < 0)
                return;
            root.kbIndex = first;
            root.focusRowItem = root.rows[first].item;
            return;
        }
        var step = dir >= 0 ? 1 : -1;
        var n = root.kbIndex + step;
        while (n >= 0 && n < root.rows.length) {
            if (root.rowVisible(root.rows[n])) {
                root.kbIndex = n;
                root.focusRowItem = root.rows[n].item;
                return;
            }
            n += step;
        }
    }

    function ensureVisibleFocus() {
        if (root.kbIndex >= 0 && root.kbIndex < root.rows.length
            && root.rowVisible(root.rows[root.kbIndex]))
            return true;
        var first = root.firstVisibleIndex();
        if (first < 0)
            return false;
        root.kbIndex = first;
        root.focusRowItem = root.rows[first].item;
        return true;
    }

    function kbAdjust(dir) {
        if (!root.rows.length)
            return;
        if (!root.ensureVisibleFocus())
            return;
        var r = root.rows[root.kbIndex];
        if (r.kind === "seg")
            root.segCycle(r, dir);
        else if (r.kind === "toggle")
            r.set(dir > 0);
        else if (r.adjust)
            r.adjust(dir);
    }

    function kbActivate() {
        if (root.kbIndex < 0 || !root.rows.length)
            return;
        if (!root.ensureVisibleFocus())
            return;
        var r = root.rows[root.kbIndex];
        if (r.activate)
            r.activate();
        else if (r.kind === "toggle")
            r.set(!r.get());
        else if (r.kind === "nav")
            root.requestSurface(r.surface);
        else if (r.kind === "seg")
            root.segCycle(r, 1);
        else if (r.adjust)
            r.adjust(1);
    }

    function closeMenus(except) {
        for (var i = 0; i < root.rows.length; i++) {
            var row = root.rows[i].item;
            if (row === undefined || row === except)
                continue;
            var ctl = row.control;
            if (ctl === undefined || ctl.length === undefined)
                continue;
            for (var j = 0; j < ctl.length; j++)
                if (ctl[j].open)
                    ctl[j].open = false;
        }
    }

    function activateRow(item) {
        root.closeMenus(item);
        var idx = root.rowIndexOf(item);
        if (idx < 0)
            return;
        root.kbIndex = idx;
        root.focusRowItem = item;
        var r = root.rows[idx];
        if (r.activate)
            r.activate();
        else if (r.kind === "toggle")
            r.set(!r.get());
        else if (r.kind === "nav")
            root.requestSurface(r.surface);
        else if (r.kind === "seg")
            root.segCycle(r, 1);
        else if (r.adjust)
            r.adjust(1);
    }

    function reportRowHover(item, hovered) {
        if (hovered) {
            root.focusRowItem = item;
            root.kbIndex = root.rowIndexOf(item);
        }
    }
}
