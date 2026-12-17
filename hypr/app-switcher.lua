-- >>> omarchy-app-switcher-alt-tab >>>
-- Alt+Tab: macOS-style app switcher (see https://github.com/LeandroCostaSantos/omarchy-app-switcher-alt-tab).
-- One icon per app; release Alt to switch. Alt+` cycles the windows of the current app.
local switching = false
local last_switch_end = 0

local function switcher(method)
  return function()
    switching = true
    hl.exec_cmd("omarchy-shell omarchy.dock " .. method)
  end
end

local function alt_released()
  if switching then
    switching = false
    last_switch_end = os.time()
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

-- Alt+Print while switching takes a screenshot instead of opening the screen-recording menu.
-- Hyprland fires the Alt release just before this bind, so a switcher that closed <=1s ago counts too.
hl.unbind("ALT + PRINT")
hl.bind("ALT + PRINT", function()
  if switching or os.time() - last_switch_end <= 1 then
    hl.exec_cmd("omarchy-capture-screenshot")
  else
    hl.exec_cmd("omarchy-capture-screenrecording --stop-recording || omarchy-menu toggle trigger.capture.screenrecord")
  end
end, { description = "Screenshot (switcher open) / Screenrecording" })
-- <<< omarchy-app-switcher-alt-tab <<<
