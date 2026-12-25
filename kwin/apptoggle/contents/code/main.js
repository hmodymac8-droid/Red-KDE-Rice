const apps = [
  { name: "Firefox", key: "F9", id: "org.mozilla.firefox",  match: ["firefox"] },
  { name: "Spotify", key: "F10", id: "com.spotify.Client",   match: ["spotify"] },
  { name: "Discord", key: "Meta+Alt+D", id: "dev.vencord.Vesktop", match: ["vesktop"] },
];

function belongs(w, app) {
  if (!w.normalWindow) return false;
  const cls = String(w.resourceClass || "").toLowerCase();
  const dfn = String(w.desktopFileName || "").toLowerCase();
  if (dfn === app.id.toLowerCase()) return true;
  return app.match.some(m => cls.includes(m) || dfn.includes(m));
}

function launch(app) {
  callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
           "org.freedesktop.systemd1.Manager", "StartUnit",
           "apptoggle-launch@" + app.id + ".service", "replace");
}

function toggle(app) {
  const stack = workspace.stackingOrder;           // bottom -> top
  const wins = stack.filter(w => belongs(w, app));
  if (wins.length === 0) { launch(app); return; }

  const active = workspace.activeWindow;
  if (active && belongs(active, app) && !active.minimized) {
    wins.forEach(w => { w.minimized = true; });
  } else {
    const target = wins[wins.length - 1];
    target.minimized = false;
    workspace.activeWindow = target;
  }
}

apps.forEach(app => {
  registerShortcut("AppToggle " + app.name, "Toggle " + app.name, app.key,
                   function () { toggle(app); });
});
