// Puts the three widgets in a centred row at the top of the main screen, with the rice's glass settings.
// Run by install.sh through plasmashell. Widgets that are already on the desktop are left alone.
var P = "com.jaxparrow07.macoswidgets.";
var glass = { autoStyle: false, blurRadiusPx: 0, chromaStrengthPct: 0, cornerRadius: 27, refractIORx100: 100, roundnessX10: 90 };
// dx = distance from the middle of the screen
var row = [
    { id: "weather",      dx: -666, y: 80, w: 432, h: 176, side: true,  extra: { tintAlphaPct: 27 } },
    { id: "city-digital", dx: -218, y: 48, w: 416, h: 240, side: false, extra: { tintAlphaPct: 27, refractThickness: 30 } },
    { id: "music",        dx:  214, y: 80, w: 416, h: 176, side: true,  extra: { tintAlphaPct: 0, refractThickness: 30, styleMode: 0 } }
];
var all = desktops().filter(function (d) { return d.screen === 0; });
if (all.length > 0) {
    var d = all[0], g = screenGeometry(0), mid = Math.round(g.width / 2);
    row.forEach(function (r) {
        if (d.widgets(P + r.id).length > 0) { print(r.id + ": already there\n"); return; }
        if (r.side && g.width < 1340) { print(r.id + ": screen too narrow, add it by hand\n"); return; }
        var w = d.addWidget(P + r.id, mid + r.dx, r.y, r.w, r.h);
        w.currentConfigGroup = ["General"];
        for (var k in glass) w.writeConfig(k, glass[k]);
        for (var e in r.extra) w.writeConfig(e, r.extra[e]);
        w.reloadConfig();
        print(r.id + ": added\n");
    });
}
