#!/usr/bin/env bash
# Puts back the files the installer replaced. Uses the OLDEST backup, which is your setup from before the rice.
set -uo pipefail
STATE="$HOME/.local/state/red-kde-rice"
BK="$(ls -d "$STATE"/backup-* 2>/dev/null | sort | head -1)"
[ -n "$BK" ] || { echo "No backup found in $STATE."; exit 1; }
echo "This restores your settings from: $BK"
echo "KDE settings you changed after installing the rice (shortcuts, window and panel settings) go back too."
read -r -p "Continue? [y/N] " a; case "$a" in y|Y|yes) ;; *) echo "Nothing was changed."; exit 0 ;; esac
SIRCA="$HOME/.local/share/red-kde-rice/sirca-shell"
if [ -x "$SIRCA/uninstall.sh" ]; then echo "Removing Sirca Shell with its own uninstaller first."; "$SIRCA/uninstall.sh"; fi
# widgets the rice added
[ -f "$BK/plasmoids.txt" ] && while IFS= read -r id; do kpackagetool6 --type=Plasma/Applet -r "$id" >/dev/null 2>&1; done < "$BK/plasmoids.txt"
# files the rice added
[ -f "$BK/new.txt" ] && while IFS= read -r f; do [ -n "$f" ] && rm -f -- "$HOME/$f"; done < "$BK/new.txt"
# files the rice replaced
[ -d "$BK/files" ] && cp -a "$BK/files/." "$HOME/"
echo "Done. Log out and back in now, before changing any settings. The backup stays in $BK."
