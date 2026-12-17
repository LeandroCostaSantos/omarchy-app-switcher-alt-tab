## What and why

<!-- What does this change, and why? Link the issue: Fixes # -->

## How I tested it

- Omarchy version (`omarchy version`):
- [ ] Opened the switcher with the real keys and released Alt to switch
- [ ] Tried hover and click, and a quick Alt+Tab tap
- [ ] `hyprctl configerrors` is empty and there are no QML errors in `journalctl --user -b`

## Checklist

- [ ] `shellcheck scripts/*.sh` passes (if shell changed)
- [ ] Patches regenerated against the stock Omarchy dock and they apply cleanly (if `Dock.qml`/`DockWindow.qml` changed)
- [ ] No network calls, no `sudo`, no new dependencies
- [ ] Dynamic text is rendered with `Text.PlainText`
- [ ] No personal data (usernames in paths, pinned apps, tokens, e-mail addresses)
- [ ] Docs and `CHANGELOG.md` updated if behavior changed
- [ ] I have the right to submit this under the MIT license
