pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/atoll"
    readonly property string todoFile: root.stateDir + "/todo.json"

    property var items: []
    property int nextId: 1

    readonly property var openItems: root.items.filter(function (i) { return !i.done; })
    readonly property var doneItems: root.items.filter(function (i) { return i.done; })
    readonly property int openCount: root.openItems.length

    function reloadTodo() {
        var arr = [];
        try {
            var t = file.text();
            if (t && t.trim().length > 0) {
                var parsed = JSON.parse(t);
                if (Array.isArray(parsed))
                    arr = parsed;
            }
        } catch (e) {
            arr = [];
        }
        var maxId = 0;
        for (var i = 0; i < arr.length; i++) {
            var n = Number(arr[i].id);
            if (n > maxId)
                maxId = n;
            if (arr[i].done === undefined)
                arr[i].done = false;
            if (arr[i].due === undefined)
                arr[i].due = "";
        }
        root.nextId = maxId + 1;
        root.items = arr;
    }

    function persist() {
        file.setText(JSON.stringify(root.items));
    }

    function add(title, due) {
        var text = (title || "").trim();
        if (text.length === 0)
            return;
        var next = root.items.slice();
        next.push({
            id: root.nextId,
            title: text,
            done: false,
            due: due || "",
            created: Date.now()
        });
        root.nextId += 1;
        root.items = next;
        root.persist();
    }

    function toggle(id) {
        var next = root.items.map(function (i) {
            if (i.id === id)
                return { id: i.id, title: i.title, done: !i.done, due: i.due, created: i.created };
            return i;
        });
        root.items = next;
        root.persist();
    }

    function remove(id) {
        root.items = root.items.filter(function (i) { return i.id !== id; });
        root.persist();
    }

    function clearDone() {
        root.items = root.items.filter(function (i) { return !i.done; });
        root.persist();
    }

    FileView {
        id: file
        path: root.todoFile
        blockLoading: true
        printErrors: false

        onLoaded: root.reloadTodo()

        onLoadFailed: function (error) {
            if (error === FileViewError.FileNotFound)
                createProc.running = true;
        }
    }

    Process {
        id: createProc
        command: ["sh", "-c",
            "dir=$1; target=$2; mkdir -p -- \"$dir\" || exit 1; "
            + "if [ ! -f \"$target\" ]; then (set -C; printf '[]' > \"$target\") 2>/dev/null || true; fi",
            "atoll-todo-init", root.stateDir, root.todoFile]
        onExited: function (exitCode) {
            if (exitCode === 0)
                file.reload();
        }
    }
}
