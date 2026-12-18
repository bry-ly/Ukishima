#!/usr/bin/env bash
# Stop only the recorder process Ukishima launched (tracked by its PID file),
# never an unrelated gpu-screen-recorder instance.
set -euo pipefail

pidfile="${XDG_STATE_HOME:-$HOME/.local/state}/ukishima/rec.pid"
[ -f "$pidfile" ] || exit 0

pid=$(head -n 1 "$pidfile" 2>/dev/null | tr -d '[:space:]')
case "$pid" in
    ''|*[!0-9]*)
        rm -f "$pidfile"
        exit 0
        ;;
esac

if kill -0 "$pid" 2>/dev/null; then
    cmd=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null || true)
    case "$cmd" in
        *gpu-screen-recorder*)
            kill -INT "$pid" 2>/dev/null || true
            ;;
    esac
fi
rm -f "$pidfile"
