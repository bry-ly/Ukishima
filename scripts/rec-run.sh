#!/usr/bin/env bash
# Launch gpu-screen-recorder for Ukishima, recording its PID so stop/poll only
# ever touch our own recorder process.
set -euo pipefail

pidfile="${XDG_STATE_HOME:-$HOME/.local/state}/ukishima/rec.pid"
mkdir -p "$(dirname -- "$pidfile")"

if ! command -v gpu-screen-recorder >/dev/null 2>&1; then
    echo "gpu-screen-recorder is not installed" >&2
    exit 127
fi

printf '%s\n' "$$" > "$pidfile"
exec gpu-screen-recorder "$@"
