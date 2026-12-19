import { createRequire } from "node:module";
const require = createRequire(import.meta.url);
const Waybar = require("./waybar.js");

let failed = 0;
function eq(actual, expected, msg) {
    const a = JSON.stringify(actual);
    const e = JSON.stringify(expected);
    if (a === e) {
        console.log(`PASS ${msg}`);
    } else {
        console.log(`FAIL ${msg}: got ${a}, want ${e}`);
        failed++;
    }
}

eq(Waybar.style("flat"), "flat", "style accepts flat");
eq(Waybar.style("rail"), "rail", "style accepts rail");
eq(Waybar.style("islands"), "islands", "style accepts islands");
eq(Waybar.style("capsule"), "capsule", "style accepts capsule");
eq(Waybar.style("minimal"), "minimal", "style accepts minimal");
eq(Waybar.style("unknown"), "flat", "style falls back to flat");
eq(Waybar.style(""), "flat", "empty style falls back to flat");
eq(Waybar.style(undefined), "flat", "undefined style falls back to flat");

eq(Waybar.heightPx("compact"), 34, "height compact is 34");
eq(Waybar.heightPx("standard"), 38, "height standard is 38");
eq(Waybar.heightPx("tall"), 44, "height tall is 44");
eq(Waybar.heightPx("huge"), 38, "invalid height falls back to standard");
eq(Waybar.heightPx(undefined), 38, "undefined height falls back to standard");

eq(Waybar.density("tight"), 0.82, "density tight");
eq(Waybar.density("regular"), 1, "density regular");
eq(Waybar.density("roomy"), 1.24, "density roomy");
eq(Waybar.density("loose"), 1, "invalid density falls back to regular");

eq(Waybar.workspaceStyle("auto"), "auto", "workspace style accepts auto");
eq(Waybar.workspaceStyle("numbers"), "numbers", "workspace style accepts numbers");
eq(Waybar.workspaceStyle("kanji"), "kanji", "workspace style accepts kanji");
eq(Waybar.workspaceStyle("roman"), "auto", "invalid workspace style falls back to auto");

eq(Waybar.workspaceLabel("2"), "2", "numeric label");
eq(Waybar.workspaceLabel("special:minimized"), "MI", "special label abbreviates");
eq(Waybar.workspaceLabel("special:"), "SP", "empty special label");

eq(Waybar.kanji("1"), "壱", "kanji 1");
eq(Waybar.kanji("9"), "玖", "kanji 9");
eq(Waybar.kanji("10"), "拾", "kanji 10");
eq(Waybar.kanji("11"), "拾壱", "kanji 11");
eq(Waybar.kanji("21"), "弐拾壱", "kanji 21");
eq(Waybar.kanji("0"), "0", "kanji keeps zero");
eq(Waybar.kanji("100"), "100", "kanji keeps out-of-range numbers");
eq(Waybar.kanji("special:minimized"), "特", "kanji special");
eq(Waybar.kanji("custom"), "custom", "kanji keeps non-numeric names");

eq(Waybar.useKanji("rail", "auto"), true, "auto rail uses kanji");
eq(Waybar.useKanji("flat", "auto"), false, "auto flat uses numbers");
eq(Waybar.useKanji("capsule", "auto"), false, "auto capsule uses numbers");
eq(Waybar.useKanji("rail", "numbers"), false, "numbers overrides rail kanji");
eq(Waybar.useKanji("flat", "kanji"), true, "kanji forces kanji on flat");
eq(Waybar.useKanji("bogus", "bogus"), false, "invalid style/workspace mode falls back to auto flat");
eq(Waybar.useKanji("bogus", "kanji"), true, "invalid style still honors kanji");

eq(Waybar.workspaceText("3", "rail", "auto"), "参", "rail auto workspace text");
eq(Waybar.workspaceText("3", "rail", "numbers"), "3", "rail numbers workspace text");
eq(Waybar.workspaceText("3", "flat", "kanji"), "参", "flat kanji workspace text");
eq(Waybar.workspaceText("special:minimized", "flat", "numbers"), "MI", "special workspace label");

eq(Waybar.specialName("special:minimized"), "Minimized", "special name minimized");
eq(Waybar.specialName("special:private"), "Private", "special name private");
eq(Waybar.specialName("special:stash"), "Stash", "special name stash");
eq(Waybar.specialName("special:scratchpad"), "Scratchpad", "special name capitalizes");
eq(Waybar.specialName("special:"), "", "empty special name");
eq(Waybar.specialName("2"), "2", "ordinary name passes through");

if (failed > 0) {
    console.log(`\n${failed} test(s) failed`);
    process.exit(1);
}
console.log("\nAll waybar tests passed");
