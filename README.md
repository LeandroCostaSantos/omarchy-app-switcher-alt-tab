# omarchy-app-switcher-alt-tab

[![CI](https://github.com/LeandroCostaSantos/omarchy-app-switcher-alt-tab/actions/workflows/ci.yml/badge.svg)](https://github.com/LeandroCostaSantos/omarchy-app-switcher-alt-tab/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A macOS-style **Alt+Tab app switcher** for [Omarchy](https://omarchy.org): one icon per *application*
(not per window), most recently used first, with mouse hover and click. It also adds the macOS
"running" dot under open apps in the dock.

Omarchy's stock Alt+Tab just cycles window focus with no overlay. Apps that create many windows
(VMware, browsers with detached tabs, IDEs) fill a window-based switcher with duplicates; this one
groups them into a single icon.

![The app switcher: one icon per app, the selected app named below](docs/app-switcher.png)

## Features

- **Alt+Tab / Alt+Shift+Tab**: move forward / backward through running apps, release Alt to switch.
  A quick tap goes straight to the previous app, with no flash.
- **Mouse**: hover an icon to select it, click to switch immediately.
- **Alt+\`**: cycle the windows of the app in front.
- **Running dot** under every app that has an open window, in the dock.
- Names the selected app and shows its window count, e.g. `VMware Workstation (4)`.
- Follows your Omarchy theme, fonts and animation settings.

## Requirements

- Omarchy with the Quickshell-based shell and Lua Hyprland config. Tested on Omarchy 4.6.1
  (`omarchy-shell`, Hyprland 0.57.2).
- `patch` (from `diffutils`/`patch`), `hyprctl` and `omarchy` on `PATH`.

## Install

```sh
git clone https://github.com/LeandroCostaSantos/omarchy-app-switcher-alt-tab
cd omarchy-app-switcher-alt-tab
./scripts/install.sh
```

The installer:

1. checks that the patches fit your installed Omarchy dock, and aborts untouched if not;
2. runs `omarchy plugin clone omarchy.dock` (your own copy under `~/.config/omarchy/plugins/`,
   so Omarchy updates never overwrite it) and applies the patches;
3. adds `src/AppSwitcher.qml` and a marked block of key bindings to `~/.config/hypr/bindings.lua`
   (backed up first);
4. reloads Hyprland and restarts the shell.

No `sudo`, no network. Read [SECURITY.md](SECURITY.md) for exactly what it touches.

## Uninstall

```sh
./scripts/uninstall.sh
```

Removes the key-binding block and the cloned dock, and restores Omarchy's own dock and Alt+Tab.

## How it works

- `src/AppSwitcher.qml` is a click-through-except-its-card overlay (`PanelWindow` on the overlay layer,
  no keyboard focus), shown on the focused monitor.
- `patches/0001-dock-app-switcher.patch` teaches the dock plugin to track recent apps, build a list of
  running apps (it already groups windows by app) and expose IPC calls:
  `omarchy-shell omarchy.dock switcherNext | switcherPrev | switcherCommit | switcherCancel | windowNext`.
- `patches/0002-dock-running-indicator.patch` draws the running dot.
- `patches/0003-dock-third-party-app-library.patch` lets the cloned dock use the shell's app library (app grid and
  launching pinned apps).
- `hypr/app-switcher.lua` binds Alt+Tab and friends, and commits the choice when Alt is released.

## Limitations

- The dock plugin is a **clone**: Omarchy changes to the stock dock do not reach it. After a big Omarchy
  update, run `./scripts/uninstall.sh` then `./scripts/install.sh` to re-apply on the new dock. CI checks
  weekly that the patches still apply to upstream Omarchy.
- If Alt is released before the switcher could register, it closes by itself after 8 seconds.
- Alt+Tab is only handled for the Alt keys; other modifier choices are not configurable yet.

## Contributing and support

- [CONTRIBUTING.md](CONTRIBUTING.md): workflow, dev setup, testing, regenerating patches.
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [SECURITY.md](SECURITY.md), [SUPPORT.md](SUPPORT.md), [CHANGELOG.md](CHANGELOG.md).

## License

[MIT](LICENSE). The patches modify code from Omarchy (also MIT); see [NOTICE.md](NOTICE.md).
Not affiliated with Omarchy.
