# Contributing

Thanks for helping! This project is small on purpose: a macOS-style Alt+Tab switcher for
[Omarchy](https://omarchy.org), shipped as one QML file plus two patches against the stock dock.
By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Ways to contribute

- **Report a bug** using the [bug report form](../../issues/new?template=bug_report.md).
- **Suggest a feature** using the [feature request form](../../issues/new?template=feature_request.md).
- **Ask a question** in [Discussions](../../discussions) (see [SUPPORT.md](SUPPORT.md)).
- **Send a pull request** for a fix, a feature, or documentation.
- **Report a security problem privately**, see [SECURITY.md](SECURITY.md). Never in a public issue.

For anything larger than a small fix, open an issue first so we can agree on the approach before you
spend time on it.

## Ground rules

- Stay **offline and dependency-free**: no network calls, no downloads, no `sudo`, no new tools needed at runtime.
- Never run or ship anything that reads keystrokes beyond the bound keys, writes outside
  `~/.config/omarchy/plugins/` and `~/.config/hypr/bindings.lua`, or interpolates untrusted text into a command.
- Render any dynamic text (app names, titles) with `textFormat: Text.PlainText`.
- Keep user-facing text, docs and comments in **English**.
- Do not include personal data (usernames in paths, pinned apps, tokens, e-mail addresses) in code, issues or PRs.

## Workflow

1. [Fork](../../fork) the repository and clone your fork.
2. Create a branch with a descriptive name: `fix/hover-flicker`, `feat/configurable-modifier`, `docs/install-notes`.
3. Make your change and test it (see below).
4. Commit with a clear message (see **Commit messages**).
5. Push and open a pull request against `main`. Fill in the template.
6. CI must pass. A maintainer will review; expect questions or requests for changes. Small, focused PRs are
   reviewed fastest.

## Development setup

You need an Omarchy desktop (see the README for the tested version) with `patch`, `hyprctl` and `grim` available.

The installer creates your own clone of the dock at `~/.config/omarchy/plugins/<your-user>.dock/`. For quick
iteration, edit the files there directly:

```sh
./scripts/install.sh                 # once
$EDITOR ~/.config/omarchy/plugins/*.dock/AppSwitcher.qml
omarchy restart shell                # the dock plugin does NOT hot-reload on save, restart the shell
```

When the change works, copy it back into the repository (`src/AppSwitcher.qml`) or regenerate the patches.

### Testing

There is no unit-test harness for the QML, so testing is by driving the real shell:

```sh
omarchy-shell omarchy.dock switcherNext     # open the switcher and select the previous app
omarchy-shell omarchy.dock switcherNext     # move the selection forward
grim -g "X,Y WxH" /tmp/switcher.png         # capture it (adjust to your monitor layout)
omarchy-shell omarchy.dock switcherCommit   # switch to the selected app (or switcherCancel)
omarchy-shell omarchy.dock windowNext       # next window of the app in front

hyprctl configerrors                        # must print nothing after changing hypr/app-switcher.lua
journalctl --user -b | grep -iE 'TypeError|ReferenceError|AppSwitcher'   # QML errors
```

Also test the real keys by hand: press and hold Alt, tap Tab, hover and click an icon, release Alt, and try a
quick Alt+Tab tap. Synthetic key tools such as `wtype` do not reliably trigger Hyprland binds.

Check at least: a single running app, many apps, an app with several windows (it must show as one icon), a
second monitor, and the dock on each edge.

### Regenerating the patches

The patches are diffs between the **stock** Omarchy dock files and your modified copies, with no timestamps:

```sh
stock=/usr/share/omarchy/shell/plugins/dock
mine=~/.config/omarchy/plugins/<your-user>.dock
diff -u --label a/Dock.qml       --label b/Dock.qml       "$stock/Dock.qml"       "$mine/Dock.qml"       > patches/0001-dock-app-switcher.patch
diff -u --label a/DockWindow.qml --label b/DockWindow.qml "$stock/DockWindow.qml" "$mine/DockWindow.qml" > patches/0002-dock-running-indicator.patch
```

Then run what CI runs, against a fresh copy of the stock dock:

```sh
scratch=$(mktemp -d) && cp -r "$stock/." "$scratch/"
for p in patches/*.patch; do patch -p1 --dry-run -d "$scratch" < "$p" && patch -p1 -d "$scratch" < "$p"; done
shellcheck scripts/*.sh
```

If a patch no longer applies after an Omarchy update, regenerate it against the new stock files in the same way.

## Code style

- **Shell:** `#!/usr/bin/env bash`, `set -euo pipefail`, quote every variable, pass `shellcheck` with no warnings.
- **QML:** follow the surrounding Omarchy style (2-space indent). Durations go through `Style.duration(ms)`,
  entrances use `Easing.OutCubic`, nothing animates from scale 0, nothing over about 300 ms.
- **Lua:** keep the bindings block between the `omarchy-app-switcher-alt-tab` markers so the installer and
  uninstaller can replace and remove it.
- Prefer small, readable changes over clever ones.

## Commit messages

- Short imperative subject (about 50 characters): `Select app under pointer on hover`.
- A body that says **why**, not only what, when it is not obvious.
- One logical change per commit. Reference issues like `Fixes #12`.

## Licensing of contributions

The project is under the [MIT License](LICENSE). By submitting a contribution you confirm that you wrote it or
have the right to submit it, and that it may be distributed under the same license. You may add a
`Signed-off-by:` line (`git commit -s`) to certify this under the [Developer Certificate of Origin](https://developercertificate.org/);
it is welcome but not required.

## Reporting bugs well

Include your Omarchy version (`omarchy version`), what you did, what you expected, and what happened. Attach the
output of `hyprctl configerrors` and the relevant `journalctl --user -b` lines. **Remove personal data** first
(usernames in paths, pinned apps, tokens). Screenshots of the switcher are welcome, but check they do not show
private windows.
