#!/usr/bin/env bash
# Manage default applications for the shell's System page.
#
# The Hyprland config (~/.config/hypr/variables.lua) is the source of truth:
# its app variables drive the compositor keybinds, so the page reads and
# writes those and mirrors a pick into xdg-mime for click handlers.
#
# Usage:
#   set-default-app.sh --probe <mime> <lua-key>
#   set-default-app.sh apply <mime> <desktop-id> <lua-key> <command>
set -euo pipefail

cfg="${HYPR_VARIABLES:-$HOME/.config/hypr/variables.lua}"

lua_value() {
    sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$cfg" 2>/dev/null | head -1
}

desktop_field() { # <file> <key>
    sed -n "s/^$2=//p" "$1" 2>/dev/null | head -1
}

exec_cmd() { # <file>: first token of Exec
    desktop_field "$1" Exec | awk '{ print $1 }'
}

desktop_for_cmd() { # <command>: the .desktop whose Exec starts with it
    local f first
    for f in /usr/share/applications/*.desktop "$HOME"/.local/share/applications/*.desktop; do
        [ -f "$f" ] || continue
        first=$(exec_cmd "$f")
        [ -n "$first" ] || continue
        if [ "$first" = "$1" ] || [ "$(basename -- "$first")" = "$1" ]; then
            printf '%s\n' "$f"
            return 0
        fi
    done
    return 0
}

# Cursor themes: the compositor's cursorTheme / cursorSize variables.
if [ "${1:-}" = --cursors ]; then
    lua_value cursorTheme
    for d in /usr/share/icons/*/cursors "$HOME"/.local/share/icons/*/cursors "$HOME"/.icons/*/cursors; do
        if [ -d "$d" ]; then basename -- "$(dirname -- "$d")"; fi
    done | sort -u
    exit 0
fi

if [ "${1:-}" = cursor ]; then
    theme=$2
    size=$(lua_value cursorSize)
    hyprctl setcursor "$theme" "${size:-24}" >/dev/null 2>&1 || true
    [ -f "$cfg" ] || exit 0
    python3 - "$cfg" cursorTheme "$theme" <<'PY'
import re
import sys
from pathlib import Path

cfg, key, value = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
s = cfg.read_text()
esc = value.replace("\\", "\\\\").replace('"', '\\"')
pat = re.compile(r'^(\s*' + re.escape(key) + r'\s*=\s*)"[^"]*"', re.M)
if pat.search(s):
    s = pat.sub(lambda m: m.group(1) + '"' + esc + '"', s, count=1)
cfg.write_text(s)
PY
    exit 0
fi

if [ "${1:-}" = --probe ]; then
    mime=$2
    key=$3
    val=$(lua_value "$key")
    d=$(desktop_for_cmd "$val")
    # Current handler: command|icon|name|desktop-id
    printf '%s|%s|%s|%s\n' "$val" \
        "$(desktop_field "${d:-/dev/null}" Icon)" \
        "$(desktop_field "${d:-/dev/null}" Name)" \
        "$(basename -- "${d:-}" 2>/dev/null)"
    # Candidates: desktop-id<TAB>name<TAB>icon<TAB>command
    for f in /usr/share/applications/*.desktop "$HOME"/.local/share/applications/*.desktop; do
        [ -f "$f" ] || continue
        grep -q "^MimeType=.*$mime" "$f" 2>/dev/null || continue
        printf '%s\t%s\t%s\t%s\n' "$(basename -- "$f")" \
            "$(desktop_field "$f" Name)" "$(desktop_field "$f" Icon)" "$(exec_cmd "$f")"
    done | sort -u
    exit 0
fi

[ "${1:-}" = apply ] || {
    echo "usage: $0 [--probe <mime> <lua-key> | apply <mime> <desktop-id> <lua-key> <command>]" >&2
    exit 2
}

mime=$2
id=$3
key=$4
cmd=$5

if [ -n "$id" ] && [ "${id%.desktop}" != "$id" ]; then
    xdg-mime default "$id" "$mime" || true
fi

[ -f "$cfg" ] || exit 0

python3 - "$cfg" "$key" "$cmd" <<'PY'
import re
import sys
from pathlib import Path

cfg, key, cmd = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
s = cfg.read_text()
esc = cmd.replace("\\", "\\\\").replace('"', '\\"')
pat = re.compile(r'^(\s*' + re.escape(key) + r'\s*=\s*)"[^"]*"', re.M)
if pat.search(s):
    s = pat.sub(lambda m: m.group(1) + '"' + esc + '"', s, count=1)
else:
    i = s.rfind("}")
    s = s[:i] + "\t" + key + ' = "' + esc + '",\n' + s[i:]
cfg.write_text(s)
PY
