# Red KDE Rice

My dark red KDE Plasma desktop: a glass top bar and dock, glass widgets, a see-through terminal, and a red fastfetch.

![The desktop with the widgets, dock and fastfetch](screenshots/desktop.png)

![The desktop with a terminal and the file manager open](screenshots/windows.png)

## What's inside

| Part | What it is |
|---|---|
| Bar, dock and glass | [Sirca Shell](https://github.com/onuroluc/sirca-shell) by **onuroluc**, with my layout and a few patches |
| Desktop widgets | Weather, clock and music from [Liquid Glass widgets](https://github.com/jaxparrow07/liquidglass-kde-widgets) by **jaxparrow07**, with my settings |
| Terminal | Konsole with a glass colour scheme and the Hack font |
| Fastfetch | Red text, a red colour bar and a picture logo |
| Wallpaper | Red Tanjiro |
| Shortcuts | See below |

## Before you install

- You need **KDE Plasma 6 on Wayland**. I use it on Fedora 45 with Plasma 6.8 and an AMD card, and I haven't tried it on any other computer.
- Sirca Shell is built from source, so it needs KDE's development packages. They are listed in [its README](https://github.com/onuroluc/sirca-shell/blob/main/shell/README.md), and its installer tells you what's missing.
- **On Fedora,** run `sudo dnf upgrade` first, and read what `dnf` plans to do before installing the development packages. If it wants to *downgrade* KDE packages, stop.
- Sirca asks for `sudo` to install a KWin effect and a Qt style. After a Plasma update these may need to be built again.
- You also need `git`, `python3`, `fastfetch` and the Hack font.

## Install

```
git clone https://github.com/hmodymac8-droid/Red-KDE-Rice
cd Red-KDE-Rice
./install.sh --dry-run    # shows what it would do, changes nothing
./install.sh
```

It asks before each part and backs up every settings file it replaces. Log out and back in when it's done.

Only want the widgets, terminal, fastfetch, wallpaper and shortcuts? Use `./install.sh --no-sirca`.

## Shortcuts

| Keys | What it does |
|---|---|
| `Meta+X` | Next desktop (loops back to the first) |
| `Meta+Q` | Close the window |
| `Meta+Z` | Open the terminal |
| `F9` / `F10` / `Meta+Alt+D` | Open, focus or hide Firefox / Spotify / Discord (optional, Flatpak versions) |

`Meta` is the Windows key. Sirca Shell adds more: press `Meta+/` to see them.

## Make it yours

- **Your city:** the weather starts on New York and the clock on Tokyo. Right-click each widget and open its settings to change it.
- **Fastfetch picture:** replace `~/.config/fastfetch/redhair.png`, or change `source` in `config.jsonc`. It needs a terminal that can show images, like Konsole.
- **Accent colour:** `glass-mode theme blue` (also amber, green, rose, teal, violet).
- **Bar and dock:** right-click them to edit.

## Undo

```
./uninstall.sh
```

This runs Sirca's own uninstaller, then puts your old settings back. Log out and back in straight after.

If your panels disappear, run `sirca-shell-switch off` in a terminal.

## The Sirca patches

- `01-plasma-6.8.patch` makes it build and run on Plasma 6.8. It's only used on 6.8 and newer.
- `02-tweaks.patch` adds an "Always hide" option for the dock, hides the bar in full screen, keeps live wallpapers when the theme changes, and fixes a crash and some Spotify details.

## Credits and licence

- **Sirca Shell** is made by [onuroluc](https://github.com/onuroluc/sirca-shell) (GPL-3.0). If you like the glass look, give that project a star.
- The **desktop widgets** are made by [jaxparrow07](https://github.com/jaxparrow07/liquidglass-kde-widgets) (GPL-3.0).
- The scripts, configs and patches here are GPL-3.0. See [LICENSE](LICENSE).
- **The artwork isn't mine and isn't covered by that licence.** The wallpaper shows Tanjiro Kamado from *Demon Slayer*, and the fastfetch picture is by an artist I couldn't identify. Both belong to their owners. If one is yours, open an issue and I'll add credit or remove it.
