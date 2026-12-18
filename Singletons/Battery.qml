pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower


Singleton {
    id: root

    readonly property var dev: UPower.displayDevice

    readonly property bool present: dev !== null && dev.ready && dev.isLaptopBattery && dev.isPresent
    readonly property var frac: dev ? Math.max(0, Math.min(1, dev.percentage)) : 0
    readonly property int pct: Math.round(frac * 100)
    readonly property int state: dev ? dev.state : UPowerDeviceState.Unknown

    readonly property bool charging: state === UPowerDeviceState.Charging
    readonly property bool full: state === UPowerDeviceState.FullyCharged || pct >= 100
    readonly property bool discharging: state === UPowerDeviceState.Discharging
    readonly property bool low: !charging && pct <= 20

    readonly property var rateW: !dev ? 0
        : (discharging ? -dev.changeRate : (charging ? dev.changeRate : 0))
    readonly property real capacityWh: dev ? dev.energyCapacity : 0

    property int profile: PowerProfile.Balanced
    property bool hasPerformance: true
    property bool _ppAttached: false

    /**
     * Hardware charge limit (UPower EnableChargeThreshold). Writes may pop a
     * polkit prompt; the state re-reads after every attempt. The end threshold
     * itself (usually 80%) comes from the firmware/hwdb, we only toggle it.
     */
    readonly property bool chargeLimitSupported: root._limitSupported
    readonly property bool chargeLimitEnabled: root._limitEnabled
    readonly property bool chargeLimitBusy: root._limitBusy
    readonly property string chargeLimitError: root._limitError
    property bool _limitSupported: false
    property bool _limitEnabled: false
    property bool _limitBusy: false
    property string _limitPath: ""
    property string _limitError: ""

    function refreshChargeLimit() {
        limitProbe.running = true;
    }

    function setChargeLimit(on) {
        if (!root._limitSupported || root._limitBusy || root._limitPath.length === 0)
            return;
        root._limitBusy = true;
        root._limitError = "";
        limitApply.command = ["busctl", "call", "org.freedesktop.UPower", root._limitPath,
            "org.freedesktop.UPower.Device", "EnableChargeThreshold", "b", on ? "true" : "false"];
        limitApply.running = true;
    }

    function _attachPP() {
        if (root._ppAttached)
            return;
        root._ppAttached = true;
        PowerProfiles.profileChanged.connect(function () {
            root.profile = PowerProfiles.profile;
        });
        PowerProfiles.hasPerformanceProfileChanged.connect(function () {
            root.hasPerformance = PowerProfiles.hasPerformanceProfile;
        });
        root.profile = PowerProfiles.profile;
        root.hasPerformance = PowerProfiles.hasPerformanceProfile;
    }

    function setProfile(p) {
        if (root._ppAttached)
            PowerProfiles.profile = p;
        root.profile = p;
    }

    readonly property string daemonState: root._daemonState
    readonly property bool daemonReady: root._daemonState === "active"
    readonly property bool enabling: root._enabling
    property string _daemonState: "unknown"
    property bool _enabling: false

    function checkDaemon() {
        daemonProbe.running = true;
    }

    function enableDaemon() {
        if (root._enabling)
            return;
        if (root._daemonState === "missing" || root._daemonState === "unknown")
            return;
        root._enabling = true;
        daemonEnable.running = true;
    }

    readonly property real energyFullDesign: root._energyFullDesign
    readonly property bool designSupported: root.energyFullDesign > 0

    readonly property var hasTime: !dev ? false
        : (charging ? dev.timeToFull > 0 : (discharging ? dev.timeToEmpty > 0 : false))
    readonly property var timeStr: !dev ? ""
        : (charging ? fmt(dev.timeToFull) : (discharging ? fmt(dev.timeToEmpty) : ""))

    readonly property string stateLabel: charging ? "Charging"
        : (full ? "On AC · Full"
        : (discharging ? "Discharging" : "On AC"))

    property string batteryDir: ""
    property real _energyFullDesign: -1

    function fmt(sec) {
        var s = Math.max(0, Math.round(sec));
        var h = Math.floor(s / 3600);
        var m = Math.floor((s % 3600) / 60);
        if (h > 0)
            return h + "h " + m + "m";
        return m + "m";
    }

    Component.onCompleted: {
        findProc.running = true;
        daemonProbe.running = true;
        limitProbe.running = true;
    }

    Process {
        id: findProc
        command: ["sh", "-c",
            "for d in /sys/class/power_supply/BAT* /sys/class/power_supply/battery; do "
            + "[ -d \"$d\" ] && printf '%s\\n' \"$d\" && break; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var dir = this.text.split("\n")[0].trim();
                if (!dir.length)
                    return;
                root.batteryDir = dir;
                sysfsReads.running = true;
            }
        }
    }

    Process {
        id: sysfsReads
        command: ["sh", "-c",
            "v=$(cat \"" + root.batteryDir + "/energy_full_design\" 2>/dev/null)"
            + " && printf 'energy_full_design=%s\\n' \"$v\""]
        stdout: StdioCollector {
            onStreamFinished: {
                var val = this.text.replace(/^.*=(.*)\s*$/, "$1").trim();
                var n = parseFloat(val);
                root._energyFullDesign = isNaN(n) ? -1 : n / 1e6;
            }
        }
    }

    Process {
        id: daemonProbe
        command: ["sh", "-c",
            "a=$(systemctl is-active power-profiles-daemon 2>/dev/null); "
            + "e=$(systemctl is-enabled power-profiles-daemon 2>/dev/null); "
            + "printf '%s|%s\\n' \"$a\" \"$e\""]
        stdout: StdioCollector {
            onStreamFinished: {
                var out = this.text.trim().split("|");
                var active = out[0] || "";
                var enabled = out[1] || "";
                root._daemonState = active === "active" ? "active"
                    : enabled === "masked" ? "masked"
                    : enabled === "enabled" || enabled === "static" || enabled === "indirect" ? "inactive"
                    : /Failed|not[ -]found|No such|does not exist/i.test(enabled) ? "missing"
                    : "unknown";
                if (root._daemonState === "active")
                    root._attachPP();
            }
        }
    }

    Process {
        id: limitProbe
        command: ["sh", "-c",
            "p=$(upower -e 2>/dev/null | grep -m1 '/battery_'); "
            + "[ -n \"$p\" ] || exit 0; "
            + "echo \"$p\"; "
            + "busctl get-property org.freedesktop.UPower \"$p\" org.freedesktop.UPower.Device ChargeThresholdSupported 2>/dev/null; "
            + "busctl get-property org.freedesktop.UPower \"$p\" org.freedesktop.UPower.Device ChargeThresholdEnabled 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.trim().split("\n");
                root._limitPath = (lines[0] || "").trim();
                root._limitSupported = (lines[1] || "").indexOf("true") >= 0;
                root._limitEnabled = (lines[2] || "").indexOf("true") >= 0;
            }
        }
    }

    Process {
        id: limitApply
        stderr: StdioCollector { id: limitErr; waitForEnd: true }
        onExited: function (exitCode) {
            root._limitBusy = false;
            if (exitCode !== 0) {
                var msg = limitErr.text.trim();
                root._limitError = msg.length > 0 ? msg : "Could not update the charge limit";
            }
            root.refreshChargeLimit();
        }
    }

    Process {
        id: daemonEnable
        command: ["pkexec", "sh", "-c",
            "systemctl unmask power-profiles-daemon"
            + " && systemctl enable --now power-profiles-daemon"]
        onExited: function (exitCode) {
            root._enabling = false;
            root.checkDaemon();
        }
    }
}
