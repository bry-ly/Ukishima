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

eq(Waybar.faceOf("full"), "full", "face full");
eq(Waybar.faceOf("glyph"), "glyph", "face glyph");
eq(Waybar.faceOf("text"), "text", "face text");
eq(Waybar.faceOf("icon"), "full", "invalid face falls back to full");
eq(Waybar.faceOf(undefined), "full", "undefined face falls back to full");


eq(Waybar.workspaceLabel("2"), "2", "numeric label");
eq(Waybar.workspaceLabel("special:minimized"), "MI", "special label abbreviates");
eq(Waybar.workspaceLabel("special:"), "SP", "empty special label");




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
