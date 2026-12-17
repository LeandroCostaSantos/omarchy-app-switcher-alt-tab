-- >>> omarchy-app-switcher-alt-tab >>>
-- Alt+Tab: macOS-style app switcher (see https://github.com/LeandroCostaSantos/omarchy-app-switcher-alt-tab).
-- One icon per app; release Alt to switch. Alt+` cycles the windows of the current app.
local switching = false

local function switcher(method)
  return function()
    switching = true
    hl.exec_cmd("omarchy-shell omarchy.dock " .. method)
  end
end

local function alt_released()
  if switching then
    switching = false
    hl.exec_cmd("omarchy-shell omarchy.dock switcherCommit")
  end
end

hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")
hl.bind("ALT + TAB", switcher("switcherNext"), { description = "App switcher next" })
hl.bind("ALT + SHIFT + TAB", switcher("switcherPrev"), { description = "App switcher previous" })
hl.bind("ALT + grave", function() hl.exec_cmd("omarchy-shell omarchy.dock windowNext") end, { description = "Next window of this app" })

local release = { release = true, transparent = true, ignore_mods = true, non_consuming = true }
hl.bind("Alt_L", alt_released, release)
hl.bind("Alt_R", alt_released, release)
-- <<< omarchy-app-switcher-alt-tab <<<
