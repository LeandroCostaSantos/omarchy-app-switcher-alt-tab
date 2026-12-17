# Changelog

## Unreleased

- Show each coding agent (Claude Code, Antigravity CLI) as its own switcher/dock icon instead of one shared
  "agent" icon: Omarchy gives every agent window the app-id `org.omarchy.agent`
  (`patches/0004-dock-split-coding-agents.patch`). Other agents fall under "Claude Code" for now.
- Alt+Print while the switcher is open takes a screenshot instead of opening the screen-recording menu.
- Fix the cloned dock's app grid being empty and pinned apps that are not running failing to open:
  recent Omarchy only gives the app library to plugins that declare the `menu` kind
  (`patches/0003-dock-third-party-app-library.patch`). The installer also updates existing installs.

## 1.0.0 - 2026-12-17

- macOS-style app switcher for Omarchy: one icon per app, most recently used first.
- Alt+Tab / Alt+Shift+Tab to move, release Alt to switch; hover and click with the mouse.
- Alt+\` cycles the windows of the current app.
- Dock shows a dot under apps that are running.
- `install.sh` / `uninstall.sh` with backups and a patch dry-run.
