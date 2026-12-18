#!/usr/bin/env bash
# Print the age in seconds of Ukishima's own running recorder, or nothing.
# Used to adopt a recording that survived a shell reload without touching
# unrelated system-wide gpu-screen-recorder processes.
set -euo pipefail

pidfile="${XDG_STATE_HOME:-$HOME/.local/state}/ukishima/rec.pid"
[ -f "$pidfile" ] || exit 0

pid=$(head -n 1 "$pidfile" 2>/dev/null | tr -d '[:space:]')
case "$pid" in
    ''|*[!0-9]*) exit 0 ;;
esac

kill -0 "$pid" 2>/dev/null || exit 0
cmd=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null || true)
case "$cmd" in
    *gpu-screen-recorder*) ;;
    *) exit 0 ;;
esac

ps -o etimes= -p "$pid" 2>/dev/null | awk '{ print $1 }'
