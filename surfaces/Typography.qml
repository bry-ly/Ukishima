pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "appcat"

    property string query: ""
    property int focusIndex: 0
    property point lastPointer: Qt.point(-1, -1)

    readonly property string resetLabel: "System default (Inter)"

    readonly property var notoKeep: ["Noto Sans", "Noto Serif", "Noto Sans Mono"]

    readonly property var families: {
        var seen = {};
        var out = [];
        var all = Theme.fontFamilies;
        for (var i = 0; i < all.length; i++) {
            var fam = all[i];
            if (!fam || fam.length === 0 || fam.charAt(0) === ".")
                continue;
            if (fam.indexOf("Noto ") === 0 && root.notoKeep.indexOf(fam) < 0)
                continue;
            if (seen[fam] === true)
                continue;
            seen[fam] = true;
            out.push(fam);
        }
        out.sort(function (a, b) { return a.toLowerCase() < b.toLowerCase() ? -1 : 1; });
        var q = root.query.trim().toLowerCase();
        var rows = [{ family: "", label: root.resetLabel, reset: true }];
        for (var k = 0; k < out.length; k++) {
            if (q.length === 0 || out[k].toLowerCase().indexOf(q) >= 0)
                rows.push({ family: out[k], label: out[k], reset: false });
        }
        return rows;
    }

    function pick(family) {
        Flags.uiFont = family;
    }

    function move(dir) {
        if (root.families.length === 0)
            return;
        root.focusIndex = Math.max(0, Math.min(root.families.length - 1, root.focusIndex + dir));
        list.positionViewAtIndex(root.focusIndex, ListView.Contain);
    }

    function activate() {
        if (root.focusIndex < 0 || root.focusIndex >= root.families.length)
            return;
        root.pick(root.families[root.focusIndex].family);
    }

    readonly property bool fontCustom: Flags.textOverride.length > 0
    readonly property color fontColorValue: root.fontCustom ? Flags.textOverride : Theme.cream
    readonly property real fontHue01: fontColorValue.hslHue >= 0 ? Math.min(1, fontColorValue.hslHue) : 0
    readonly property real fontSat01: fontColorValue.hslSaturation >= 0 ? Math.max(0.3, Math.min(1, fontColorValue.hslSaturation)) : 0.3
    readonly property real fontWorkLight01: 0.5
    readonly property color sliderKnob: "#e6e6e6"
    readonly property color sliderKnobRing: Qt.rgba(0, 0, 0, 0.45)

    function rgbHex(c) {
        return Theme.hexUpper(c);
    }

    readonly property string fontSub: root.fontCustom
        ? "Custom · " + Flags.textOverride.toUpperCase()
        : ("Follows theme · " + root.rgbHex(Theme.cream))

    function setFontCustom(on) {
        if (on) {
            if (Flags.textOverride.length === 0)
                Flags.textOverride = root.rgbHex(Theme.cream);
            fontHueSlider.value = root.fontHue01;
            fontSatSlider.value = root.fontSat01;
        } else {
            Flags.textOverride = "";
        }
    }

    function setFontHsl(hDeg, s01, l01) {
        var hue01 = Math.max(0, Math.min(1, hDeg / 360));
        var col = Qt.hsla(hue01, Math.max(0.05, Math.min(1, s01)), Math.max(0.05, Math.min(1, l01)), 1);
        Flags.textOverride = root.rgbHex(col);
    }

    rows: [
        { item: glyphRow, kind: "toggle", get: function () { return Flags.showGlyphs; }, set: function (v) { Flags.showGlyphs = v; } },
        { item: colorRow, kind: "toggle", get: function () { return root.fontCustom; }, set: function (v) { root.setFontCustom(v); } }
    ]

    onActiveChanged: {
        if (active) {
            focusIndex = 0;
            Qt.callLater(searchField.forceActiveFocus);
        } else {
            query = "";
            searchField.text = "";
        }
    }

    glyph: "字"
    title: "TYPOGRAPHY"
    showBack: true

    SettingsSection {
        s: root.s
        text: "Font family"
        topPad: 2
    }

    Item {
        width: parent.width
        height: 28 * root.s

        Text {
            id: searchGlyph
            anchors.left: parent.left
            anchors.leftMargin: 4 * root.s
            anchors.verticalCenter: parent.verticalCenter
            visible: Flags.showGlyphs
            width: Flags.showGlyphs ? implicitWidth : 0
            text: "探"
            color: Theme.dim
            font.family: Theme.fontJp
            font.weight: Theme.fontJpWeight
            font.pixelSize: 15 * root.s
        }

        TextField {
            id: searchField
            anchors.left: searchGlyph.right
            anchors.leftMargin: Flags.showGlyphs ? 9 * root.s : 4 * root.s
            anchors.right: parent.right
            anchors.rightMargin: 4 * root.s
            anchors.verticalCenter: parent.verticalCenter
            background: null
            padding: 0
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 13 * root.s
            placeholderText: "search fonts"
            placeholderTextColor: Theme.faint
            selectByMouse: true
            selectionColor: Theme.verm
            onTextChanged: {
                root.query = text;
                root.focusIndex = 0;
            }
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Down) {
                    root.move(1);
                    e.accepted = true;
                } else if (e.key === Qt.Key_Up) {
                    root.move(-1);
                    e.accepted = true;
                } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                    root.activate();
                    e.accepted = true;
                }
            }
        }

        Rectangle {
            anchors.left: searchField.left
            anchors.right: searchField.right
            anchors.top: searchField.bottom
            anchors.topMargin: 3 * root.s
            height: 1
            color: Theme.faint
            opacity: searchField.activeFocus ? 0.7 : 0.18
            Behavior on opacity { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }
        }
    }

    Item {
        id: listFrame
        width: parent.width
        height: Math.min(list.contentHeight, 210 * root.s)

        ListView {
            id: list
            anchors.fill: parent
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.families

            delegate: Item {
                id: frow
                required property int index
                required property var modelData

                readonly property bool isReset: frow.modelData.reset === true
                readonly property bool selected: frow.isReset
                    ? Flags.uiFont.length === 0
                    : Flags.uiFont === frow.modelData.family
                readonly property bool focused: root.focusIndex === frow.index

                width: ListView.view.width
                height: 36 * root.s

                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: (m) => {
                        var g = rowArea.mapToItem(null, m.x, m.y);
                        if (g.x !== root.lastPointer.x || g.y !== root.lastPointer.y) {
                            root.lastPointer = Qt.point(g.x, g.y);
                            root.focusIndex = frow.index;
                        }
                    }
                    onClicked: root.pick(frow.modelData.family)
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 2 * root.s
                    anchors.bottomMargin: 2 * root.s
                    radius: 9 * root.s
                    color: frow.selected
                        ? Qt.alpha(Theme.vermLit, 0.14)
                        : (frow.focused ? Theme.frameBg : "transparent")
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12 * root.s
                    anchors.right: tick.left
                    anchors.rightMargin: 10 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    text: frow.modelData.label
                    color: frow.selected ? Theme.vermLit : Theme.cream
                    font.family: frow.isReset ? Theme.font : frow.modelData.family
                    font.pixelSize: 14 * root.s
                    font.weight: frow.selected ? Font.DemiBold : Font.Medium
                    elide: Text.ElideRight
                }

                Rectangle {
                    id: tick
                    anchors.right: parent.right
                    anchors.rightMargin: 14 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    visible: frow.selected
                    width: 6 * root.s
                    height: 6 * root.s
                    radius: width / 2
                    color: Theme.vermLit
                }
            }
        }

        WheelScroller {
            anchors.fill: parent
            s: root.s
            flick: list
        }
    }

    SettingsSection {
        s: root.s
        text: "Symbols"
    }

    SettingsRow {
        id: glyphRow
        surface: root
        name: "Japanese glyphs"
        icon: "language"
        sub: "Use kanji glyphs across the pill, menus and settings"

        LinkToggle {
            s: root.s
            on: Flags.showGlyphs
            onToggled: Flags.showGlyphs = !Flags.showGlyphs
        }
    }

    SettingsSection {
        s: root.s
        text: "Text color"
    }

    SettingsRow {
        id: colorRow
        surface: root
        name: "Custom text color"
        icon: "type"
        sub: root.fontSub

        Item {
            width: fontChip.width + 10 * root.s + fontToggle.width
            height: 26 * root.s

            Rectangle {
                id: fontChip
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 20 * root.s
                height: 20 * root.s
                radius: 6 * root.s
                color: root.fontColorValue
                border.width: 1
                border.color: Theme.hairSoft
                Behavior on color { ColorAnimation { duration: Motion.fast } }
            }

            LinkToggle {
                id: fontToggle
                anchors.left: fontChip.right
                anchors.leftMargin: 10 * root.s
                anchors.verticalCenter: parent.verticalCenter
                s: root.s
                on: root.fontCustom
                onToggled: root.setFontCustom(!root.fontCustom)
            }
        }
    }

    Item {
        id: fontSection
        width: parent.width
        height: root.fontCustom ? fontPanel.implicitHeight : 0
        clip: true
        Behavior on height { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }

        Column {
            id: fontPanel
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 12 * root.s
            anchors.rightMargin: 12 * root.s
            topPadding: 4 * root.s
            bottomPadding: 16 * root.s
            spacing: 14 * root.s

            Item {
                width: parent.width
                height: 26 * root.s

                Slider {
                    id: fontHueSlider
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    height: 26 * root.s
                    from: 0
                    to: 1
                    stepSize: 0.005
                    onValueChanged: if (pressed) root.setFontHsl(Math.round(fontHueSlider.value * 359), root.fontSat01, root.fontWorkLight01)
                    onMoved: root.setFontHsl(Math.round(fontHueSlider.value * 359), root.fontSat01, root.fontWorkLight01)
                    Component.onCompleted: fontHueSlider.value = root.fontHue01

                    background: Rectangle {
                        y: fontHueSlider.availableHeight / 2 - 7 * root.s
                        width: fontHueSlider.availableWidth
                        height: 14 * root.s
                        radius: 7 * root.s
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: Qt.hsla(0.0, 0.7, 0.5, 1) }
                            GradientStop { position: 1 / 6; color: Qt.hsla(1 / 6, 0.7, 0.5, 1) }
                            GradientStop { position: 2 / 6; color: Qt.hsla(2 / 6, 0.7, 0.5, 1) }
                            GradientStop { position: 3 / 6; color: Qt.hsla(3 / 6, 0.7, 0.5, 1) }
                            GradientStop { position: 4 / 6; color: Qt.hsla(4 / 6, 0.7, 0.5, 1) }
                            GradientStop { position: 5 / 6; color: Qt.hsla(5 / 6, 0.7, 0.5, 1) }
                            GradientStop { position: 1.0; color: Qt.hsla(1.0, 0.7, 0.5, 1) }
                        }
                    }
                    handle: Rectangle {
                        x: fontHueSlider.leftPadding + fontHueSlider.visualPosition * (fontHueSlider.availableWidth - width)
                        y: fontHueSlider.availableHeight / 2 - height / 2
                        width: 16 * root.s
                        height: 16 * root.s
                        radius: width / 2
                        color: root.sliderKnob
                        border.width: 2.5 * root.s
                        border.color: root.sliderKnobRing
                    }
                }
            }

            Item {
                width: parent.width
                height: 26 * root.s

                Slider {
                    id: fontSatSlider
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    height: 26 * root.s
                    from: 0
                    to: 1
                    stepSize: 0.005
                    onValueChanged: if (pressed) root.setFontHsl(root.fontHue01 * 359, fontSatSlider.value, root.fontWorkLight01)
                    onMoved: root.setFontHsl(root.fontHue01 * 359, fontSatSlider.value, root.fontWorkLight01)
                    Component.onCompleted: fontSatSlider.value = root.fontSat01

                    background: Rectangle {
                        y: fontSatSlider.availableHeight / 2 - 7 * root.s
                        width: fontSatSlider.availableWidth
                        height: 14 * root.s
                        radius: 7 * root.s
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: Qt.hsla(root.fontHue01, 0.0, 0.5, 1) }
                            GradientStop { position: 0.5; color: Qt.hsla(root.fontHue01, 0.5, 0.5, 1) }
                            GradientStop { position: 1.0; color: Qt.hsla(root.fontHue01, 1.0, 0.5, 1) }
                        }
                    }
                    handle: Rectangle {
                        x: fontSatSlider.leftPadding + fontSatSlider.visualPosition * (fontSatSlider.availableWidth - width)
                        y: fontSatSlider.availableHeight / 2 - height / 2
                        width: 16 * root.s
                        height: 16 * root.s
                        radius: width / 2
                        color: root.sliderKnob
                        border.width: 2.5 * root.s
                        border.color: root.sliderKnobRing
                    }
                }
            }

            Item {
                width: parent.width
                height: Math.max(34 * root.s, fontHexField.implicitHeight)

                Rectangle {
                    id: fontPickSwatch
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34 * root.s
                    height: 34 * root.s
                    radius: 9 * root.s
                    color: root.fontColorValue
                    border.width: 1
                    border.color: Theme.border
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                }

                Text {
                    id: fontHexHint
                    anchors.left: fontPickSwatch.right
                    anchors.leftMargin: 12 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    text: "#"
                    color: Theme.faint
                    font.family: Theme.font
                    font.pixelSize: 14 * root.s
                    font.weight: Font.DemiBold
                }

                TextField {
                    id: fontHexField
                    anchors.left: fontHexHint.right
                    anchors.leftMargin: 6 * root.s
                    anchors.right: parent.right
                    anchors.rightMargin: 12 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    background: null
                    padding: 0
                    color: Theme.cream
                    font.family: Theme.font
                    font.pixelSize: 13 * root.s
                    font.features: { "tnum": 1 }
                    selectByMouse: true
                    selectionColor: Theme.verm
                    maximumLength: 6

                    onActiveFocusChanged: if (!activeFocus) text = "";

                    function commit() {
                        var c = Theme.parseHex(text);
                        if (c) {
                            Flags.textOverride = Theme.hexUpper(c);
                            fontHueSlider.value = root.fontHue01;
                            fontSatSlider.value = root.fontSat01;
                        }
                        text = "";
                        focus = false;
                    }

                    onAccepted: commit()
                    onEditingFinished: commit()

                    Keys.onPressed: (e) => {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                            commit();
                            e.accepted = true;
                        } else if (e.key === Qt.Key_Space) {
                            e.accepted = true;
                        }
                    }
                }

                Rectangle {
                    anchors.left: fontHexField.left
                    anchors.right: fontHexField.right
                    anchors.top: fontHexField.bottom
                    anchors.topMargin: 3 * root.s
                    height: 1
                    color: Theme.faint
                    opacity: fontHexField.activeFocus ? 0.7 : 0.18
                    Behavior on opacity { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }
                }
            }
        }
    }

}
