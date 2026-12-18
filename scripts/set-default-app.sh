#!/usr/bin/env bash
# Manage default applications and the cursor for the shell's System page.
#
# The Hyprland config (~/.config/hypr/variables.lua) is the source of truth:
# its app variables drive the compositor keybinds, so the page reads and
# writes those and mirrors a pick into xdg-mime for click handlers. Writes are
# atomic, keep a backup, and are checked with luac when it is installed.
#
# Usage:
#   set-default-app.sh --probe <mime> <lua-key>
#   set-default-app.sh apply <mime> <desktop-id> <lua-key> <command>
#   set-default-app.sh --cursors
#   set-default-app.sh cursor <theme>
set -euo pipefail

exec python3 - "$@" <<'PY'
import os
import re
import shlex
import shutil
import stat
import subprocess
import sys
import tempfile
from pathlib import Path

HOME = Path.home()
CFG = Path(os.environ.get("HYPR_VARIABLES") or (HOME / ".config/hypr/variables.lua"))


def fail(message, code=1):
    if message:
        print(message, file=sys.stderr)
    raise SystemExit(code)


def lua_unescape(value):
    out = []
    i = 0
    while i < len(value):
        c = value[i]
        if c == "\\" and i + 1 < len(value):
            nxt = value[i + 1]
            out.append({"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\"}.get(nxt, nxt))
            i += 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def lua_escape(value):
    return value.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def lua_value(text, key):
    pat = re.compile(r'^\s*' + re.escape(key) + r'\s*=\s*"((?:\\.|[^"\\])*)"', re.M)
    m = pat.search(text)
    return lua_unescape(m.group(1)) if m else ""


def read_cfg():
    try:
        return CFG.read_text()
    except FileNotFoundError:
        return ""


def validate_lua_temp(path):
    for name in ("luac", "luac5.4", "luac5.3", "luac5.2"):
        luac = shutil.which(name)
        if not luac:
            continue
        proc = subprocess.run([luac, "-p", str(path)], capture_output=True, text=True)
        if proc.returncode != 0:
            raise RuntimeError((proc.stderr or proc.stdout or "Lua syntax check failed").strip())
        return
    # No luac available: still require balanced quote/escape by checking our
    # own rewrite didn't truncate the file.
    if not path.read_text().rstrip().endswith("}"):
        raise RuntimeError("Generated variables.lua does not end with a closing brace")


def write_lua_text(new_text, keep_backup=True):
    CFG.parent.mkdir(parents=True, exist_ok=True)
    old_text = read_cfg()
    mode = stat.S_IMODE(CFG.stat().st_mode) if CFG.exists() else 0o644
    fd, tmp_name = tempfile.mkstemp(prefix=".variables.lua.ukishima.", dir=str(CFG.parent))
    tmp = Path(tmp_name)
    try:
        with os.fdopen(fd, "w") as handle:
            handle.write(new_text)
        os.chmod(tmp, mode)
        validate_lua_temp(tmp)
        if keep_backup and CFG.exists():
            backup = CFG.with_name(CFG.name + ".ukishima.bak")
            shutil.copy2(CFG, backup)
        os.replace(tmp, CFG)
    except Exception:
        try:
            tmp.unlink()
        except OSError:
            pass
        raise
    return old_text


def set_lua_value(key, value):
    text = read_cfg()
    if not text.strip():
        fail("variables.lua was not found")
    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", key):
        fail("Invalid variables.lua key")
    escaped = lua_escape(value)
    pat = re.compile(r'^(\s*' + re.escape(key) + r'\s*=\s*)"(?:\\.|[^"\\])*"', re.M)
    if pat.search(text):
        new_text = pat.sub(lambda m: m.group(1) + '"' + escaped + '"', text, count=1)
    else:
        close = text.rfind("}")
        if close < 0:
            fail("variables.lua has no closing brace")
        prefix = text[:close].rstrip()
        if prefix and not prefix.endswith((",", "{")):
            prefix += ","
        new_text = prefix + "\n\t" + key + ' = "' + escaped + '",\n' + text[close:]
    return write_lua_text(new_text)


def desktop_field(text, key):
    in_entry = False
    for raw in text.splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("[") and line.endswith("]"):
            in_entry = line == "[Desktop Entry]"
            continue
        if not in_entry or "=" not in line:
            continue
        k, v = line.split("=", 1)
        if k == key:
            return v.strip()
    return ""


def application_dirs():
    dirs = []
    data_home = Path(os.environ.get("XDG_DATA_HOME") or (HOME / ".local/share"))
    dirs.append(data_home / "applications")
    for part in os.environ.get("XDG_DATA_DIRS", "/usr/local/share:/usr/share").split(":"):
        if part:
            dirs.append(Path(part) / "applications")
    # Common Flatpak exports when not listed in XDG_DATA_DIRS.
    dirs.extend([
        HOME / ".local/share/flatpak/exports/share/applications",
        Path("/var/lib/flatpak/exports/share/applications"),
        Path("/usr/share/applications"),
    ])
    seen = set()
    out = []
    for d in dirs:
        try:
            key = str(d.resolve())
        except OSError:
            key = str(d)
        if key in seen or not d.is_dir():
            continue
        seen.add(key)
        out.append(d)
    return out


def parse_desktop(path):
    try:
        text = path.read_text(errors="replace")
    except OSError:
        return None
    entry = {
        "id": path.name,
        "path": path,
        "name": desktop_field(text, "Name") or path.stem,
        "icon": desktop_field(text, "Icon"),
        "exec": desktop_field(text, "Exec"),
        "type": desktop_field(text, "Type") or "Application",
        "nodisplay": desktop_field(text, "NoDisplay").lower() in ("true", "1", "yes"),
        "hidden": desktop_field(text, "Hidden").lower() in ("true", "1", "yes"),
        "mimes": desktop_field(text, "MimeType"),
    }
    return entry


def load_desktops():
    entries = {}
    for directory in application_dirs():
        try:
            files = sorted(directory.glob("*.desktop"), key=lambda p: p.name)
        except OSError:
            continue
        for path in files:
            if path.name in entries:
                continue
            entry = parse_desktop(path)
            if not entry or entry["type"] != "Application" or entry["nodisplay"] or entry["hidden"]:
                continue
            entries[entry["id"]] = entry
    return entries


def exec_tokens(entry):
    raw = entry.get("exec", "").strip()
    if not raw:
        return []
    try:
        tokens = shlex.split(raw)
    except ValueError:
        tokens = raw.split()
    cleaned = []
    for token in tokens:
        if re.fullmatch(r"%[fFuUdDnNickvm]", token):
            continue
        cleaned.append(token)
    while cleaned:
        head = cleaned[0]
        if head == "env" or head.endswith("/env"):
            cleaned.pop(0)
            continue
        if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*=.*", head):
            cleaned.pop(0)
            continue
        break
    return cleaned


def exec_command(entry):
    tokens = exec_tokens(entry)
    if not tokens:
        return ""
    base = os.path.basename(tokens[0])
    if base in ("flatpak", "snap") and len(tokens) > 1:
        return " ".join(tokens)
    return tokens[0]


def desktop_for_cmd(cmd, entries):
    if not cmd:
        return None
    exact = None
    first = None
    base_match = None
    cmd_base = os.path.basename(cmd.strip().strip('"'))
    for entry_id in sorted(entries):
        entry = entries[entry_id]
        tokens = exec_tokens(entry)
        if not tokens:
            continue
        full = exec_command(entry)
        if full == cmd or full.strip() == cmd.strip():
            exact = exact or entry
        if tokens[0] == cmd or (" ".join(tokens) if len(tokens) > 1 and os.path.basename(tokens[0]) in ("flatpak", "snap") else tokens[0]) == cmd:
            first = first or entry
        if os.path.basename(tokens[0]) == cmd_base:
            base_match = base_match or entry
    return exact or first or base_match


def mime_candidates(mime, entries):
    out = []
    for entry_id in sorted(entries):
        entry = entries[entry_id]
        tokens = [t for t in entry.get("mimes", "").split(";") if t]
        if mime not in tokens:
            continue
        cmd = exec_command(entry)
        if not cmd:
            continue
        out.append((entry["id"], entry["name"], entry["icon"], cmd))
    return out


def hyprctl_cursor(theme):
    if not os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        return
    hyprctl = shutil.which("hyprctl")
    if not hyprctl:
        return
    size = lua_value(read_cfg(), "cursorSize") or "24"
    subprocess.run([hyprctl, "setcursor", theme, size], capture_output=True, text=True)


def cursor_themes():
    dirs = [
        HOME / ".icons",
        HOME / ".local/share/icons",
        Path("/usr/share/icons"),
    ]
    for part in os.environ.get("XDG_DATA_DIRS", "/usr/local/share:/usr/share").split(":"):
        if part:
            dirs.append(Path(part) / "icons")
    themes = set()
    for root in dirs:
        if not root.is_dir():
            continue
        try:
            children = list(root.iterdir())
        except OSError:
            continue
        for child in children:
            if child.is_dir() and (child / "cursors").is_dir():
                themes.add(child.name)
    return sorted(themes)


args = sys.argv[1:]
if not args:
    fail("usage: see script header", 2)

if args[0] == "--cursors":
    print(lua_value(read_cfg(), "cursorTheme"))
    for theme in cursor_themes():
        print(theme)
    raise SystemExit(0)

if args[0] == "cursor":
    if len(args) < 2 or not args[1].strip():
        fail("missing cursor theme")
    theme = args[1].strip()
    try:
        set_lua_value("cursorTheme", theme)
    except Exception as error:
        fail(str(error))
    hyprctl_cursor(theme)
    raise SystemExit(0)

if args[0] == "--probe":
    if len(args) < 3:
        fail("usage: --probe <mime> <lua-key>", 2)
    mime, key = args[1], args[2]
    entries = load_desktops()
    val = lua_value(read_cfg(), key)
    current = desktop_for_cmd(val, entries) if val else None
    if current is None:
        try:
            proc = subprocess.run(["xdg-mime", "query", "default", mime],
                                  capture_output=True, text=True, timeout=5)
            desktop_id = (proc.stdout or "").strip()
            if desktop_id:
                current = entries.get(desktop_id)
        except Exception:
            current = None
    if current is not None and (not val):
        val = exec_command(current)
    if current is not None:
        print("%s|%s|%s|%s" % (val, current["icon"], current["name"], current["id"]))
    else:
        print("%s||%s|" % (val, val))
    for entry_id, name, icon, cmd in mime_candidates(mime, entries):
        print("%s\t%s\t%s\t%s" % (entry_id, name, icon, cmd))
    raise SystemExit(0)

if args[0] == "apply":
    if len(args) < 5:
        fail("usage: apply <mime> <desktop-id> <lua-key> <command>", 2)
    mime, desktop_id, key, cmd = args[1], args[2], args[3], args[4]
    entries = load_desktops()
    if desktop_id.endswith(".desktop") and desktop_id in entries:
        derived = exec_command(entries[desktop_id])
        if derived:
            cmd = derived
    if not cmd.strip():
        fail("No command to store")
    old_text = read_cfg()
    try:
        set_lua_value(key, cmd)
    except Exception as error:
        fail(str(error))
    if desktop_id.endswith(".desktop") and desktop_id in entries:
        try:
            proc = subprocess.run(["xdg-mime", "default", desktop_id, mime],
                                  capture_output=True, text=True)
        except Exception as error:
            try:
                write_lua_text(old_text, keep_backup=False)
            except Exception:
                pass
            fail("Could not update the default handler: %s" % error)
        if proc.returncode != 0:
            try:
                write_lua_text(old_text, keep_backup=False)
            except Exception:
                pass
            fail("Could not update the default handler: %s" % ((proc.stderr or proc.stdout or "").strip()))
    raise SystemExit(0)

fail("unknown command: %s" % args[0], 2)
PY
