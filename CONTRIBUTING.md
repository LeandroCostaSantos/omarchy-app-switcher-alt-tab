# Contributing

Issues and pull requests are welcome.

- Keep the project dependency-free and offline: no network calls, no `sudo`, no downloads.
- Shell scripts must pass `shellcheck` and use `set -euo pipefail`.
- If you change `Dock.qml` or `DockWindow.qml`, regenerate the patches against the stock Omarchy files
  (`diff -u --label a/Dock.qml --label b/Dock.qml <stock> <modified>`) and make sure CI still applies them.
- Say which Omarchy version you tested on (`omarchy version`).
- Do not paste personal data (paths with your username, pinned apps, tokens) into issues or PRs.
