#!/usr/bin/env bash
# Red KDE Rice installer.   ./install.sh             asks before each part
#                           ./install.sh --dry-run   shows what would happen, changes nothing
#                           ./install.sh --no-sirca  only the small parts (terminal, fastfetch, shortcuts, wallpaper)
# Every file it replaces is backed up first. ./uninstall.sh puts them back.
set -uo pipefail
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
SIRCA_REPO="https://github.com/onuroluc/sirca-shell"
SIRCA_COMMIT="4e30237"                                   # the version these patches were made for
SIRCA_DIR="$HOME/.local/share/red-kde-rice/sirca-shell"  # must stay there: Sirca runs its theme tools from it
LG_REPO="https://github.com/jaxparrow07/liquidglass-kde-widgets"
STATE="$HOME/.local/state/red-kde-rice"
WALLS="$HOME/.local/share/wallpapers/red-kde-rice"
DRY=0; SIRCA=1
for a in "$@"; do case "$a" in
    --dry-run) DRY=1 ;; --no-sirca) SIRCA=0 ;;
    -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $a"; exit 2 ;; esac; done
[ "$(id -u)" = 0 ] && { echo "Run this as your own user, not root."; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }
ok()   { printf '  \e[32m✓\e[0m %s\n' "$*"; }
warn() { printf '  \e[33m!\e[0m %s\n' "$*"; }
head_() { printf '\n\e[1m%s\e[0m\n' "$*"; }
ask()  { [ $DRY = 1 ] && return 0; local a; read -r -p "$1 [Y/n] " a || return 1; case "${a:-y}" in y|Y|yes) return 0 ;; *) return 1 ;; esac; }
run()  { if [ $DRY = 1 ]; then printf '  [dry run] %s\n' "$*"; else "$@"; fi; }
QDBUS="$(command -v qdbus6 || command -v qdbus-qt6 || true)"

BK="$STATE/backup-$(date +%Y%m%d-%H%M%S)"
backup() { # backup FILE: keep a copy, or note that it did not exist. Only the first call per file counts.
    [ $DRY = 1 ] && return 0
    local rel="${1#"$HOME"/}"
    [ -e "$BK/files/$rel" ] && return 0
    grep -qxF -- "$rel" "$BK/new.txt" 2>/dev/null && return 0
    mkdir -p "$BK/files/$(dirname "$rel")"
    if [ -e "$1" ]; then cp -a "$1" "$BK/files/$rel"; else printf '%s\n' "$rel" >> "$BK/new.txt"; fi; }
put() { # put SOURCE TARGET
    backup "$2"; run mkdir -p "$(dirname "$2")"; run cp "$1" "$2"; }

head_ "Checking your system"
PV="$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1)"
case "$PV" in 6.*) ok "KDE Plasma $PV" ;; *) echo "KDE Plasma 6 is required (found: ${PV:-none})."; exit 1 ;; esac
[ "${XDG_SESSION_TYPE:-}" = wayland ] && ok "Wayland" || { warn "Not a Wayland session: Sirca Shell will be skipped."; SIRCA=0; }
for t in fastfetch git python3; do have $t || warn "$t is not installed"; done
[ -n "$(fc-list ':family=Hack' 2>/dev/null)" ] || warn "The Hack font is not installed: the terminal will use another font"
[ $DRY = 1 ] || mkdir -p "$BK"

if [ $SIRCA = 1 ]; then
    head_ "Sirca Shell (the bar, dock and glass)"
    echo "  Made by onuroluc: $SIRCA_REPO"
    echo "  Its own installer runs next, explains each risk and asks again. It uses sudo for the KWin effect and Qt style."
    if ask "  Install it?"; then
        have git || { echo "git is needed."; exit 1; }
        if [ -d "$SIRCA_DIR" ]; then ok "already downloaded: $SIRCA_DIR"
        else
            run mkdir -p "$(dirname "$SIRCA_DIR")"
            T="$SIRCA_DIR.part"; run rm -rf "$T"          # renamed only once it is complete
            run git clone -q "$SIRCA_REPO" "$T" || exit 1
            run git -C "$T" checkout -q "$SIRCA_COMMIT" || exit 1
            # The first patch follows API changes in Plasma 6.8 and does not build on older versions.
            if [ "${PV#6.}" -ge 8 ]; then run git -C "$T" apply "$HERE/sirca/patches/01-plasma-6.8.patch" || exit 1; fi
            run git -C "$T" apply "$HERE/sirca/patches/02-tweaks.patch" || exit 1
            run mv "$T" "$SIRCA_DIR" || exit 1
        fi
        for f in kdeglobals kwinrc kscreenlockerrc sirca-shell/config.json; do backup "$HOME/.config/$f"; done
        if run "$SIRCA_DIR/install.sh" --parts "shell effect look mode lock qt" && { [ $DRY = 1 ] || [ -x "$HOME/.local/bin/sirca-shell-setup" ]; }; then
            run "$HOME/.local/bin/sirca-shell-setup" import "$HERE/sirca/setup.json"
            run "$HOME/.local/bin/glass-mode" theme red
            run "$HOME/.local/bin/sirca-shell-switch" on
        else warn "Sirca Shell was not installed. The rest continues."; fi
    fi
fi

head_ "Terminal (Konsole)"
if ask "  Install the glass colour scheme and make this the default profile?"; then
    put "$HERE/konsole/SircaGlass.colorscheme" "$HOME/.local/share/konsole/SircaGlass.colorscheme"
    put "$HERE/konsole/RedRice.profile" "$HOME/.local/share/konsole/RedRice.profile"
    backup "$HOME/.config/konsolerc"
    run kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile RedRice.profile
    ok "open a new terminal window to see it"
fi

head_ "Fastfetch"
if ask "  Install the red fastfetch setup?"; then
    put "$HERE/fastfetch/redhair.png" "$HOME/.config/fastfetch/redhair.png"
    put "$HERE/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    ok "type: fastfetch"
fi

head_ "Wallpaper"
if ask "  Use the red wallpaper?"; then
    W="$WALLS/tanjiro-red.png"
    backup "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
    put "$HERE/wallpaper/tanjiro-red.png" "$W"
    if [ -x "$HOME/.local/bin/glass-mode" ]; then run "$HOME/.local/bin/glass-mode" wallpaper dark "$W"; fi
    run plasma-apply-wallpaperimage "$W"
fi

head_ "Desktop widgets (weather, clock, music)"
echo "  Made by jaxparrow07: $LG_REPO"
if ask "  Install them and put them on your desktop?"; then
    if [ $DRY = 1 ] || have kpackagetool6; then
        # 3476bcc is the version in the screenshots; the later one also loads on Plasma older than 6.7
        LG_COMMIT=3476bcc; [ "${PV#6.}" -lt 7 ] && LG_COMMIT=3d8e15c
        T="$(mktemp -d)"; good=1
        run git clone -q "$LG_REPO" "$T/lg" && run git -C "$T/lg" checkout -q "$LG_COMMIT" || good=0
        backup "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
        [ $good = 1 ] && for w in weather city-digital music; do
            id="com.jaxparrow07.macoswidgets.$w"
            if [ -d "$HOME/.local/share/plasma/plasmoids/$id" ]; then ok "$w is already installed"
            elif run kpackagetool6 --type=Plasma/Applet -i "$T/lg/packages/$w" >/dev/null; then [ $DRY = 1 ] || echo "$id" >> "$BK/plasmoids.txt"
            else good=0; fi
        done
        rm -rf "$T"
        if [ $good = 1 ] && [ -n "$QDBUS" ]; then
            if [ $DRY = 1 ]; then echo "  [dry run] place the widgets with widgets/place.js"
                ok "right-click the weather and clock widgets to set your own city"
            elif out="$("$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$HERE/widgets/place.js")" 2>&1)" && [ -n "$out" ]; then
                printf '%s\n' "$out" | sed 's/^/  /'; ok "right-click the weather and clock widgets to set your own city"
            else warn "Installed, but not placed. Add them by hand: right-click the desktop, Enter Edit Mode, Add Widgets."; fi
        else warn "The widgets were not installed."; fi
    else warn "kpackagetool6 is missing: skipped."; fi
fi

head_ "Shortcuts"
echo "  Meta+X next desktop (loops) · Meta+Q close window · Meta+Z terminal"
echo "  Meta+Q normally opens KDE's Activity Switcher; that shortcut is removed."
if ask "  Set them?"; then
    backup "$HOME/.config/kglobalshortcutsrc"; backup "$HOME/.config/kwinrc"
    key() { run busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel setForeignShortcut asai 4 "$@"; }
    # key codes are Qt's: Meta 0x10000000 plus the letter
    key plasmashell "manage activities" plasmashell "Show Activity Switcher" 0
    key kwin "Switch to Next Desktop" KWin "Switch to Next Desktop" 1 $((0x10000058))
    # Meta+Q is added to whatever already closes windows (Alt+F4 stays)
    META_Q=$((0x10000051))
    read -r -a cur <<<"$(busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel shortcut as 4 kwin "Window Close" KWin "Close Window" 2>/dev/null)"
    keys=(); for k in "${cur[@]:2}"; do [ "$k" != 0 ] && [ "$k" != "$META_Q" ] && keys+=("$k"); done; keys+=("$META_Q")
    key kwin "Window Close" KWin "Close Window" "${#keys[@]}" "${keys[@]}"
    run kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.konsole.desktop --key _launch "Meta+Z"
    run kwriteconfig6 --file kwinrc --group Windows --key RollOverDesktops --type bool true
    if [ -n "$QDBUS" ]; then
        n="$("$QDBUS" org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager.count 2>/dev/null || echo 2)"
        [ "$n" -lt 2 ] && run "$QDBUS" org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager.createDesktop 1 "Desktop 2"
        run "$QDBUS" org.kde.KWin /KWin reconfigure
    fi
    ok "Meta+Z works after your next login"
fi

head_ "App keys (optional)"
echo "  F9 Firefox · F10 Spotify · Meta+Alt+D Discord (Vesktop): open, focus or hide with one key. Needs the Flatpak versions."
if ask "  Install them?"; then
    for f in metadata.json contents/code/main.js; do put "$HERE/kwin/apptoggle/$f" "$HOME/.local/share/kwin/scripts/apptoggle/$f"; done
    put "$HERE/kwin/apptoggle-launch@.service" "$HOME/.config/systemd/user/apptoggle-launch@.service"
    backup "$HOME/.config/kwinrc"
    run systemctl --user daemon-reload
    run kwriteconfig6 --file kwinrc --group Plugins --key apptoggleEnabled --type bool true
    [ -n "$QDBUS" ] && run "$QDBUS" org.kde.KWin /KWin reconfigure
fi

head_ "Done"
[ $DRY = 1 ] && echo "  Dry run: nothing was changed." || echo "  Log out and back in to see everything. Backup: $BK"
