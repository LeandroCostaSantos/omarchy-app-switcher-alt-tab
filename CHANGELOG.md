# Changelog

## Unreleased

- Fix the cloned dock's app grid being empty and pinned apps that are not running failing to open:
  recent Omarchy only gives the app library to plugins that declare the `menu` kind
  (`patches/0003-dock-third-party-app-library.patch`). The installer also updates existing installs.

## 1.0.0 - 2026-12-17

- macOS-style app switcher for Omarchy: one icon per app, most recently used first.
- Alt+Tab / Alt+Shift+Tab to move, release Alt to switch; hover and click with the mouse.
- Alt+\` cycles the windows of the current app.
- Dock shows a dot under apps that are running.
- `install.sh` / `uninstall.sh` with backups and a patch dry-run.
