# Security

## Reporting a vulnerability

Please report security problems privately through GitHub's
["Report a vulnerability"](../../security/advisories/new) form on this repository,
not in a public issue.

## What this project does on your machine

Everything below is deliberately small so it can be audited in a few minutes.

- **No network access.** Neither the scripts nor the QML fetch, download or send anything.
- **No root.** `scripts/install.sh` and `scripts/uninstall.sh` need no `sudo`;
  they only write inside `~/.config/omarchy/plugins/` and `~/.config/hypr/bindings.lua`.
- **Backups first.** `bindings.lua` is copied to `bindings.lua.bak.<timestamp>` before every change,
  and the uninstaller removes only the marked block it added.
- **Patches are verified before use.** The installer dry-runs both patches against the installed
  Omarchy dock and aborts without changing anything if they do not apply.
- **Fixed commands only.** The key bindings run exactly these commands, with no user-controlled input:
  `omarchy-shell omarchy.dock switcherNext | switcherPrev | switcherCommit | windowNext`.
- **No keylogging.** The bindings react to the Alt, Tab and grave keys only. The overlay never takes
  keyboard focus and receives no keystrokes; it only accepts mouse input over its own card.
- **Plain-text rendering.** App names shown in the switcher are rendered with `Text.PlainText`, so a
  window or app name containing markup cannot load resources or change the layout.
- **Runs inside the Omarchy shell.** Like any shell plugin, the QML runs unsandboxed with your user's
  privileges. Read `src/AppSwitcher.qml` and `patches/` before installing, as you would for any plugin.

## Supply chain

The repository has no dependencies and no build step. CI only runs `shellcheck` and checks that the
patches still apply to the latest upstream Omarchy.
