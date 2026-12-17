#!/usr/bin/env bash
# Installs the app switcher into the current user's Omarchy config.
# Needs no root and no network. Every file it touches is backed up first.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
plugins="${HOME}/.config/omarchy/plugins"
bindings="${HOME}/.config/hypr/bindings.lua"
upstream="${OMARCHY_PATH:-/usr/share/omarchy}/shell/plugins/dock"
begin='-- >>> omarchy-app-switcher-alt-tab >>>'

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
for tool in omarchy patch hyprctl; do
  command -v "$tool" >/dev/null || die "'$tool' not found; this needs an Omarchy desktop."
done
[[ -d "$upstream" ]] || die "Omarchy dock plugin not found at $upstream."
[[ -f "$bindings" ]] || die "$bindings not found."

# Find an already-installed copy (a cloned dock that has AppSwitcher.qml).
installed=""
for dir in "$plugins"/*.dock; do
  [[ -f "$dir/AppSwitcher.qml" ]] && installed="$dir"
done

if [[ -z "$installed" ]]; then
  # Prove the patches fit this Omarchy version before changing anything.
  scratch="$(mktemp -d)"
  trap 'rm -rf "$scratch"' EXIT
  cp -r "$upstream/." "$scratch/"
  for p in "$repo"/patches/*.patch; do
    patch -p1 --dry-run -s -d "$scratch" < "$p" >/dev/null \
      || die "$(basename "$p") does not apply to this Omarchy version; nothing was changed. Please open an issue."
    patch -p1 -s -d "$scratch" < "$p" >/dev/null
  done

  out="$(omarchy plugin clone omarchy.dock)"
  installed="$(sed -n 's/^Cloned .* to \(.*\) and switched to .*/\1/p' <<<"$out" | head -n1)"
  [[ -d "$installed" ]] || die "could not locate the cloned dock plugin."
  for p in "$repo"/patches/*.patch; do
    patch -p1 -s -d "$installed" < "$p"
  done
else
  # An older install: bring it up to date with any patch it does not have yet.
  for p in "$repo"/patches/*.patch; do
    if patch -p1 -R --dry-run -s -d "$installed" < "$p" >/dev/null 2>&1; then continue; fi
    patch -p1 --dry-run -s -d "$installed" < "$p" >/dev/null \
      || die "$(basename "$p") does not apply to $installed; nothing was changed. Please open an issue."
    patch -p1 -s -d "$installed" < "$p"
  done
fi

install -m 0644 "$repo/src/AppSwitcher.qml" "$installed/AppSwitcher.qml"
printf 'Dock plugin: %s\n' "$installed"

# Key bindings: replace our block if present, otherwise append it.
cp -- "$bindings" "$bindings.bak.$(date +%s)"
if grep -qF -- "$begin" "$bindings"; then
  sed -i '/-- >>> omarchy-app-switcher-alt-tab >>>/,/-- <<< omarchy-app-switcher-alt-tab <<</d' "$bindings"
fi
{ printf '\n'; cat "$repo/hypr/app-switcher.lua"; } >> "$bindings"

hyprctl reload >/dev/null
omarchy restart shell
errors="$(hyprctl configerrors || true)"
[[ -z "${errors//[[:space:]]/}" ]] || { printf 'Hyprland reported config errors:\n%s\n' "$errors" >&2; exit 1; }
printf 'Done. Press Alt+Tab.\n'
