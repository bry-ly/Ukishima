#!/usr/bin/env bash
# Flash a message OSD through the running Ukishima shell.
# Usage: osd.sh [-i icon] [-m message] [-p 0-100] [-o monitor] [text...]
# Example: osd.sh -i wifi -m "Connected" -p 100
set -euo pipefail

icon=""
message=""
progress=""
monitor=""

while (($#)); do
    case $1 in
        -i | --icon) icon=$2; shift 2 ;;
        -m | --message) message=$2; shift 2 ;;
        -p | --progress) progress=$2; shift 2 ;;
        -o | --monitor) monitor=$2; shift 2 ;;
        -h | --help) sed -n '2,3p' "$0"; exit 0 ;;
        *) message="${message:+$message }$1"; shift ;;
    esac
done

exec qs ipc --path "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" call ukishima osd "$monitor" "$icon" "$message" "$progress"
