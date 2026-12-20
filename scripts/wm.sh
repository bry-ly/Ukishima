#!/bin/sh
if [ -n "${NIRI_SOCKET:-}" ]; then
    ATOLL_WM=niri
else
    case "${ATOLL_WM:-}" in
        hypr | hyprland) ATOLL_WM=hyprland ;;
        niri) ATOLL_WM=niri ;;
        generic) ATOLL_WM=generic ;;
        *)
            if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
                ATOLL_WM=hyprland
            else
                case "${XDG_CURRENT_DESKTOP:-}" in
                    *Hyprland* | *hyprland*) ATOLL_WM=hyprland ;;
                    *niri* | *Niri*) ATOLL_WM=niri ;;
                    *) ATOLL_WM=generic ;;
                esac
            fi
            ;;
    esac
fi
export ATOLL_WM
