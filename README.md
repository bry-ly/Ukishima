# 浮島 Ukishima

> A Quickshell desktop shell for Hyprland and niri.

Ukishima (浮島, *"floating island"*) puts a pill at the top of every monitor and a dock along the bottom. The pill expands in place into surfaces — launcher, media, settings and the rest — rather than opening separate panels. It can also run as an edge-to-edge top bar instead of the pill, with surfaces opening under the module that launched them. It is a self-contained Quickshell config and does not install compositor bindings or keybinds. The optional System tools page writes default-app and cursor choices to `~/.config/hypr/variables.lua` (your Hyprland config) when you pick an app or cursor there.

## Preview

<p align="center">
<a href="https://ukishima.uklab.workers.dev/">
  <img src="assets/ukishima-readme-banner.png" width="100%" alt="Ukishima">
</a>
</p>

Explore the animated showcase, features and settings on the [Ukishima website](https://ukishima.uklab.workers.dev/).

## Features

- **Pill** — hovering expands it into a row of modules; surfaces open from the pill and fold back into it when dismissed. Right-clicking the pill cycles through the media surface, the timer, and up to two more surfaces chosen under **Settings → Interface → Right-click**. The launcher offers five faces (Default, Tiles, Rail, Spotlight, Console) and seven positions (auto from the pill, corners, center and bottom edges) under **Settings → Appearance → Surface styles**.
- **Dock** — pinned and running apps, hover magnification, window previews, auto-hide, and its own theme. Its behavior, appearance and motion live under **Settings → Dock** (or the dock's own settings button), and its Apps panel opens centered, above the dock or in a screen corner under **Dock → Behavior & motion → App launcher**.
- **Waybar display** — switch the pill to an edge-to-edge bar under **Settings → Bar & Pill → Pill display**, then pick one of five chrome styles (Flat, Rail, Islands, Capsule, Minimal), bar height (Compact, Standard, Tall), module density, workspace labels (Auto, Numbers, Kanji) and the Minimal scrim on the same page. Toggle individual pill and Waybar modules under **Settings → Bar & Pill → Modules**; Glass, opacity and contrast under **Settings → Appearance → Glass** apply to the bar too. Clicking the bar or its chevron opens the drawer, and surfaces open in popups anchored under the launching module.
- **Surfaces** — launcher, emoji, weather, calendar, media player, mixer, utilities (screenshots, colour picker and quick toggles), wallpaper browser and Wallhaven search, screen recorder (with live OSD and status indicator, timer optional), clipboard, Wi-Fi (with a scannable share QR), Bluetooth, battery (with charging limit on supported hardware), power menu, system monitor, scratchpad, file tray, profile and settings.
- **Keybindings cheatsheet** — a searchable, scrollable list of Hyprland binds under **Interface → Keybindings** (or `page "" keybinds`).
- **System tools** — default-app pickers driven by `~/.config/hypr/variables.lua`, mirroring picks to `xdg-mime`, plus cursor theme selection.
- **Generic OSD** — flash an icon, message and optional progress bar from scripts or keybinds with `scripts/osd.sh` or the `osd` IPC call; choose its position under **Interface → OSD position**.
- **Audio EQ** — the sound surface carries a ten-band equalizer with live spectrum, bass/treble/widen shelves and AutoEQ headphone profiles, alongside per-app volume and mic gain.
- **AI usage** — a **智 AI USAGE** surface in the pill reads OpenCode's Go plan meters and local token totals, refreshed every 15 minutes.
- **Wallpapers** — shuffled image wallpapers through `awww` with configurable transitions, video wallpapers through `mpvpaper`, a cover/contain/stretch/center fit, and a palette taken from the current wallpaper.
- **Compositor-aware** — workspaces, window state, keyboard layout, lock backends and dependency checks follow Hyprland or niri. Hyprland-only features are hidden on niri.
- **Extras** — night light (Hyprland) with Off / On / Scheduled modes, temperature and start/end times in Utilities; game mode, keep-awake and a fork-aware updater (shows branch, tracking remote and ahead/behind status, and fast-forwards a clean fork branch safely).

## Requirements

- Linux with Wayland, running **Hyprland** or **niri**
- **Quickshell** 0.3.0 or newer
- **PipeWire** for the audio EQ (the rest of the audio uses Quickshell's own bindings)
- The command-line tools listed in [Dependencies](docs/DEPENDENCIES.md)

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/amanhex/Ukishima/master/remote-install.sh | bash
```

The installer clones into `~/.local/share/quickshell/ukishima`, checks the tools your compositor needs, and prints the startup line for your compositor config. If that directory already contains a clean official `master` checkout, it offers to update it; anything else is left untouched.

## Launch

**Hyprland** (`~/.config/hypr/hyprland.conf`):

```ini
exec-once = ~/.local/share/quickshell/ukishima/launch.sh
```

**Hyprland — Lua**:

```lua
hl.exec_cmd("~/.local/share/quickshell/ukishima/launch.sh")
```

**niri** (`~/.config/niri/config.kdl`):

```kdl
spawn-at-startup "sh" "-c" "exec $HOME/.local/share/quickshell/ukishima/launch.sh"
```

Start `awww-daemon` alongside the shell so wallpapers apply immediately:

```ini
# Hyprland
exec-once = awww-daemon
```

```kdl
# niri
spawn-at-startup "awww-daemon"
```

## Keybinds

Ukishima does not install keybindings. Call its IPC from your own, for example:

```bash
qs -p ~/.local/share/quickshell/ukishima ipc call ukishima launcher ""
```

See the [Keybindings & IPC Guide](docs/KEYBINDINGS.md) for Hyprland, Hyprland Lua and niri examples, plus the full IPC list.

## Lock

Ukishima provides its own lockscreen and can also hand off to an external locker:

- **Hyprland** — Hyprlock or Quickshell
- **niri** — swaylock or Quickshell

Choose a backend under **Settings → Lock screen**, then bind `~/.local/share/quickshell/ukishima/scripts/lock.sh` to a shortcut.

## Update

Open **Settings → Updates & dependencies** and choose **Check for Updates** / **Check fork updates**. On a clean fork branch it shows the branch, tracking remote, and ahead/behind status, and fast-forwards the tracked branch when clean (uncommitted changes block it). On a clean official `master` checkout it keeps the upstream release updater. After updating it reloads the shell.

You can also run the install command again. It asks before updating and, like the in-app updater, only touches a clean `master` checkout that tracks `origin/master`; local changes and development checkouts are left alone.

## Troubleshooting

Quickshell output is written to `$XDG_STATE_HOME/ukishima/ukishima.log` (default `~/.local/state/ukishima/ukishima.log`), with one rotated copy, and is also printed to the terminal when you launch from one. The log can contain file paths, so check it before posting it publicly. To see which tools are missing, run:

```bash
~/.local/share/quickshell/ukishima/scripts/check-deps.sh
```

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/amanhex/Ukishima/master/uninstall.sh | bash
```

The script asks for confirmation, stops a running shell, and removes the application directory, settings, state, caches and generated wallpaper stills. It refuses to remove a modified or non-`master` git checkout. Your own wallpapers, other applications and compositor configuration are not touched. Remove the startup line and any keybindings afterwards.

## Credits

Built on top of [**Ricelin**](https://github.com/Gakuseei/Ricelin) by [**Gakuseei**](https://github.com/Gakuseei) — the pill concept, the morphing-surface architecture and most of the original codebase. All credit for the base code goes to the original author.

The media, mixer, system monitor, scratchpad and lock screen surface styles are inspired by [**Chaldea**](https://github.com/Aleph1-9012/Chaldea) by [**Aleph1-9012**](https://github.com/Aleph1-9012).
