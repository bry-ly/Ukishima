# Keybindings and IPC

Ukishima does not install compositor keybindings. Add only the actions you want to your own configuration. The examples use `~/.local/share/quickshell/ukishima`; adjust the path if you installed elsewhere.

## Start at login

**Hyprland — hyprlang**

```ini
exec-once = ~/.local/share/quickshell/ukishima/launch.sh
exec-once = awww-daemon
```

**Hyprland — Lua**

```lua
hl.exec_cmd("~/.local/share/quickshell/ukishima/launch.sh")
hl.exec_cmd("awww-daemon")
```

**niri — KDL**

```kdl
spawn-at-startup "sh" "-c" "exec $HOME/.local/share/quickshell/ukishima/launch.sh"
spawn-at-startup "awww-daemon"
```

## Example bindings

The Quickshell IPC command opens the named surface on the focused monitor when the monitor argument is `""`.

**Hyprland — hyprlang**

```ini
bind = SUPER SHIFT, W, exec, qs -p ~/.local/share/quickshell/ukishima ipc call ukishima wallpaper ""
bind = SUPER SHIFT, V, exec, qs -p ~/.local/share/quickshell/ukishima ipc call ukishima clipboard ""
bind = SUPER, slash, exec, qs -p ~/.local/share/quickshell/ukishima ipc call ukishima launcher ""
bind = SUPER, N, exec, qs -p ~/.local/share/quickshell/ukishima ipc call ukishima notifications ""
bind = SUPER, L, exec, ~/.local/share/quickshell/ukishima/scripts/lock.sh
```

**Hyprland — Lua**

`var_mainMod` should be replaced with the main modifier variable in your config.

```lua
local uk = "qs -p ~/.local/share/quickshell/ukishima"
hl.bind(var_mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(uk .. " ipc call ukishima wallpaper \"\""))
hl.bind(var_mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(uk .. " ipc call ukishima clipboard \"\""))
hl.bind(var_mainMod .. " + slash", hl.dsp.exec_cmd(uk .. " ipc call ukishima launcher \"\""))
hl.bind(var_mainMod .. " + N", hl.dsp.exec_cmd(uk .. " ipc call ukishima notifications \"\""))
hl.bind(var_mainMod .. " + L", hl.dsp.exec_cmd("~/.local/share/quickshell/ukishima/scripts/lock.sh"))
```

**niri — KDL**

`Mod` is Super by default. niri's `spawn-sh` runs each command through a shell.

```kdl
binds {
    Mod+Shift+W { spawn-sh "qs -p $HOME/.local/share/quickshell/ukishima ipc call ukishima wallpaper \"\""; }
    Mod+Shift+V { spawn-sh "qs -p $HOME/.local/share/quickshell/ukishima ipc call ukishima clipboard \"\""; }
    Mod+Slash { spawn-sh "qs -p $HOME/.local/share/quickshell/ukishima ipc call ukishima launcher \"\""; }
    Mod+N { spawn-sh "qs -p $HOME/.local/share/quickshell/ukishima ipc call ukishima notifications \"\""; }
    Mod+L { spawn-sh "$HOME/.local/share/quickshell/ukishima/scripts/lock.sh"; }
}
```

For media keys on niri, use niri's native bindings. Ukishima's global shortcut provider is Hyprland-only.

## IPC reference

List the calls exposed by the running shell:

```bash
qs -p ~/.local/share/quickshell/ukishima ipc show
```

Open the launcher on the focused monitor:

```bash
qs -p ~/.local/share/quickshell/ukishima ipc call ukishima launcher ""
```

Calling a surface again toggles it closed. Most surface calls accept a monitor name; use `""` for the focused monitor (also the default for `quickRecord`, `peek`, `launcher`, `osd`, `wifiQr` and `aiUsage`).

- `launcher` — app launcher
- `wallpaper` — wallpaper strip and Wallhaven search
- `clipboard` — clipboard history
- `notifications` — notification history
- `battery` — battery surface
- `sound` — per-app volume and output device surface
- `mixer` — audio mixer; `eq` toggles the equalizer and `eqMode <name>` picks an EQ profile
- `sysmon` / `system` — system monitor
- `recorder` / `record` / `screenrec` — screen recorder
- `quickRecord` — start, stop, cancel or dismiss quick recording
- `gameMode` — toggle game mode
- `power` — power menu
- `peek` — toggle the pill's peek view
- `hide` — close the open surface
- `page` — open a surface by name (e.g. `page "" keybinds` or `page "" systemtools`); unknown names are ignored
- `aiUsage` — open or close the AI subscription usage surface
- `wifiQr` — open or close the Wi-Fi share QR card for the focused monitor's active Wi-Fi connection
- `osd` — flash a generic message OSD: `mon icon message progress` (progress is 0–100, or `""` to omit the bar); `scripts/osd.sh` wraps this
- `unloadAll` — free closed surfaces
- `minimizeWindow` / `restoreWindow` — minimize or restore a Hyprland window
- `emoji` — emoji picker
- `calendar` — calendar
- `media` — media surface, when a player is running
- `utilities` / `tools` — screenshots, colour picker and quick toggles
- `scratch` — scratchpad
- `fileTray` — file tray
- `screenshot` — region screenshot (slurp) without opening a surface
- `screenshotScreen` — capture the focused monitor without opening a surface
- `page` also opens any settings/surface name: `appearance` (Settings root), `appcat` (Appearance), `display` (Bar & Pill), `modules`, `surfacestyles` (Surface styles), `theme`, `accent`, `glass`, `typography` (with `fontpicker` and `fontcolor` kept as aliases), `wallpapersettings` (Wallpaper), `interface`, `rightclick`, `locksettings`, `systemtools`, `profile` (System info), `update` (Updates & dependencies), and `dock` (opens the Dock settings panel), plus `keybinds`, `wifi`, `bt`, and `weather`

Send a message OSD from a script or keybind:

```bash
~/.local/share/quickshell/ukishima/scripts/osd.sh -i wifi -m "Connected" -p 100
# or directly:
qs -p ~/.local/share/quickshell/ukishima ipc call ukishima osd "" wifi "Connected" 100
```

Locking is started with `scripts/lock.sh`; it is not an IPC surface. `awww-daemon` can be started at login or left for the shell to start on demand.

## Waybar display

Choose **Waybar** as the pill display under **Settings → Bar & Pill → Pill display**. The same page selects the chrome style (Flat, Rail, Islands, Capsule or Minimal), bar height (Compact, Standard or Tall), module density, workspace labels (Auto, Numbers or Kanji), the Minimal scrim, auto-hide and the window gap. Toggle individual pill and Waybar modules under **Settings → Bar & Pill → Modules** — workspaces, clock, recording chip and drawer chevron stay visible. Glass material, opacity and contrast under **Settings → Appearance → Glass** apply to Waybar as well; launcher, media and panel variants live under **Settings → Appearance → Surface styles**, and the lockscreen style under **Settings → Lock screen → Visual style**.

Clicking the bar or its chevron toggles the drawer; module clicks and IPC surface calls open surfaces in popups anchored under the bar, clamped to the screen edges. While the bar is retracted by auto-hide, workspace switches can still show the workspace OSD according to **Settings → Interface → Feedback → Workspace OSD**; `hide` closes the open surface or drawer.
