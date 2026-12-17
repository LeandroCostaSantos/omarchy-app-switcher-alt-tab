#!/usr/bin/env bash
# Removes the key bindings and the cloned dock plugin, restoring Omarchy's own dock.
set -euo pipefail

plugins="${HOME}/.config/omarchy/plugins"
bindings="${HOME}/.config/hypr/bindings.lua"

if [[ -f "$bindings" ]] && grep -qF -- '-- >>> omarchy-app-switcher-alt-tab >>>' "$bindings"; then
  cp -- "$bindings" "$bindings.bak.$(date +%s)"
  sed -i '/-- >>> omarchy-app-switcher-alt-tab >>>/,/-- <<< omarchy-app-switcher-alt-tab <<</d' "$bindings"
fi

for dir in "$plugins"/*.dock; do
  [[ -f "$dir/AppSwitcher.qml" ]] || continue
  omarchy plugin remove "$(basename "$dir")" --yes
done

hyprctl reload >/dev/null
omarchy restart shell
printf 'Removed. Omarchy'\''s default Alt+Tab and dock are back.\n'
