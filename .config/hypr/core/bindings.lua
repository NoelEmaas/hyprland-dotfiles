local scripts = os.getenv("HOME") .. "/scripts/"

local function run(command)
  return hl.dsp.exec_cmd(command)
end

local function script(command)
  return run(scripts .. command)
end

local function panel(name)
  return run("qs ipc call panel toggle " .. name)
end

local function ipc(target, call)
  return run("qs ipc call " .. target .. " " .. call)
end

local function bind(keys, description, dispatcher, options)
  local opts = options or {}
  opts.description = description
  hl.bind(keys, dispatcher, opts)
end

local function tap(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

local function in_terminal()
  local window = hl.get_active_window()
  for _, tag in ipairs(window and window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return true
    end
  end
  return false
end

local function clipboard(key)
  return function()
    if in_terminal() then
      tap("CTRL SHIFT", key)()
    else
      tap("CTRL", key)()
    end
  end
end

local function to_monitor(direction)
  return function()
    local target = hl.get_monitor(direction)
    if target then
      hl.dispatch(hl.dsp.window.move({ monitor = target.name }))
    end
  end
end

local terminal = os.getenv("TERMINAL") or "foot"
local repeating = { locked = true, repeating = true }
local locked = { locked = true }

bind("SUPER + RETURN", "Terminal", run(terminal))
bind("SUPER + SHIFT + RETURN", "Browser", run("xdg-open https://"))
bind("SUPER + SHIFT + B", "Browser", run("xdg-open https://"))
bind("SUPER + SHIFT + F", "File manager", run("xdg-open " .. os.getenv("HOME")))

bind("SUPER + SPACE", "Launcher", panel("launcher"))
bind("SUPER + ALT + SPACE", "Apps", ipc("launcher", "toggle apps"))
bind("SUPER + CTRL + C", "Capture", ipc("launcher", "toggle capture"))
bind("SUPER + CTRL + O", "Toggles", ipc("launcher", "toggle toggle"))
bind("SUPER + CTRL + T", "Themes", ipc("launcher", "toggle theme"))
bind("SUPER + K", "Key bindings", ipc("launcher", "toggle keybindings"))
bind("SUPER + ESCAPE", "Lock, sleep, restart or shut down", panel("session"))
bind("XF86PowerOff", "Lock, sleep, restart or shut down", panel("session"), locked)
bind("SUPER + SHIFT + V", "Clipboard", panel("clipboard"))
bind("SUPER + CTRL + V", "Clipboard", panel("clipboard"))
bind("SUPER + N", "Notifications", panel("notifications"))
bind("SUPER + S", "LocalSend", panel("localsend"))
bind("SUPER + M", "Spotify", panel("spotify"))
bind("SUPER + SHIFT + G", "GitHub", panel("github"))
bind("SUPER + SHIFT + L", "Linear", panel("linear"))
bind("SUPER + GRAVE", "Workspace overview", panel("overview"))
bind("SUPER + CTRL + L", "Lock", script("lock.sh"))

bind("ALT + TAB", "Next window", hl.dsp.global("shell:switcher-next"))
bind("ALT + SHIFT + TAB", "Previous window", hl.dsp.global("shell:switcher-prev"))
bind("ALT + Alt_L", "Choose window", hl.dsp.global("shell:switcher-commit"), { release = true, transparent = true, ignore_mods = true, non_consuming = true })
bind("ALT + Alt_R", "Choose window", hl.dsp.global("shell:switcher-commit"), { release = true, transparent = true, ignore_mods = true, non_consuming = true })
bind("ALT + ESCAPE", "Cancel window switch", hl.dsp.global("shell:switcher-cancel"), { non_consuming = true })

bind("PRINT", "Screenshot", script("screenshot.sh screen"))
bind("SHIFT + PRINT", "Screenshot a window", script("screenshot.sh window"))
bind("SUPER + SHIFT + S", "Screenshot an area", script("screenshot.sh region"))
bind("SUPER + PRINT", "Color picker", run("pkill hyprpicker || hyprpicker -a"))
bind("SUPER + CTRL + I", "Toggle locking on idle", script("idle.sh toggle"))
bind("SUPER + CTRL + N", "Toggle night light", script("nightlight.sh toggle"))

bind("SUPER + A", "Select all", tap("CTRL", "A"))
bind("SUPER + C", "Universal copy", clipboard("C"))
bind("SUPER + V", "Universal paste", clipboard("V"))
bind("SUPER + X", "Universal cut", tap("CTRL", "X"))

bind("XF86AudioRaiseVolume", "Volume up", script("volume.sh up"), repeating)
bind("XF86AudioLowerVolume", "Volume down", script("volume.sh down"), repeating)
bind("ALT + XF86AudioRaiseVolume", "Volume up a little", script("volume.sh up-fine"), repeating)
bind("ALT + XF86AudioLowerVolume", "Volume down a little", script("volume.sh down-fine"), repeating)
bind("XF86AudioMute", "Mute", script("volume.sh mute"), locked)
bind("XF86AudioMicMute", "Mute microphone", script("volume.sh mic-mute"), locked)

bind("XF86MonBrightnessUp", "Brightness up", script("brightness.sh up"), repeating)
bind("XF86MonBrightnessDown", "Brightness down", script("brightness.sh down"), repeating)
bind("ALT + XF86MonBrightnessUp", "Brightness up a little", script("brightness.sh up-fine"), repeating)
bind("ALT + XF86MonBrightnessDown", "Brightness down a little", script("brightness.sh down-fine"), repeating)
bind("SHIFT + XF86MonBrightnessUp", "Full brightness", script("brightness.sh max"), locked)
bind("SHIFT + XF86MonBrightnessDown", "Lowest brightness", script("brightness.sh min"), locked)
bind("XF86KbdBrightnessUp", "Keyboard light up", script("brightness.sh keyboard-up"), repeating)
bind("XF86KbdBrightnessDown", "Keyboard light down", script("brightness.sh keyboard-down"), repeating)
bind("XF86KbdLightOnOff", "Keyboard light", script("brightness.sh keyboard-cycle"), locked)

bind("XF86AudioPlay", "Play or pause", ipc("media", "playPause"), locked)
bind("XF86AudioPause", "Play or pause", ipc("media", "playPause"), locked)
bind("XF86AudioNext", "Next track", ipc("media", "next"), locked)
bind("XF86AudioPrev", "Previous track", ipc("media", "previous"), locked)
bind("SHIFT + XF86AudioPlay", "Switch player", ipc("media", "sourceSwitch"), locked)

bind("SUPER + Q", "Close window", hl.dsp.window.close())
bind("SUPER + J", "Toggle window split", hl.dsp.layout("togglesplit"))
bind("SUPER + T", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + ALT + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + ALT + S", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
bind("SUPER + SHIFT + ALT + S", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

for _, direction in ipairs({ { "LEFT", "l" }, { "RIGHT", "r" }, { "UP", "u" }, { "DOWN", "d" } }) do
  local key, towards = direction[1], direction[2]
  bind("SUPER + " .. key, "Focus " .. key:lower(), hl.dsp.focus({ direction = towards }))
  bind("SUPER + SHIFT + " .. key, "Swap window " .. key:lower(), hl.dsp.window.swap({ direction = towards }))
  bind("SUPER + SHIFT + CTRL + " .. key, "Move window to monitor " .. key:lower(), to_monitor(towards))
end

for workspace = 1, 10 do
  local key = "code:" .. (workspace + 9)
  local name = tostring(workspace)
  bind("SUPER + " .. key, "Workspace " .. name, hl.dsp.focus({ workspace = name }))
  bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. name, hl.dsp.window.move({ workspace = name }))
  bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. name, hl.dsp.window.move({ workspace = name, follow = false }))
end

bind("SUPER + TAB", "Next workspace", hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + CTRL + TAB", "Former workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))
bind("CTRL + ALT + TAB", "Next monitor", hl.dsp.focus({ monitor = "+1" }))

for _, step in ipairs({ { "", 100 }, { "ALT + ", 25 }, { "CTRL + ", 300 } }) do
  local mods, size = step[1], step[2]
  bind("SUPER + " .. mods .. "code:20", "Widen window", hl.dsp.window.resize({ x = -size, y = 0, relative = true }))
  bind("SUPER + " .. mods .. "code:21", "Narrow window", hl.dsp.window.resize({ x = size, y = 0, relative = true }))
  bind("SUPER + SHIFT + " .. mods .. "code:20", "Shorten window", hl.dsp.window.resize({ x = 0, y = -size, relative = true }))
  bind("SUPER + SHIFT + " .. mods .. "code:21", "Lengthen window", hl.dsp.window.resize({ x = 0, y = size, relative = true }))
end

bind("SUPER + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })
bind("SUPER + mouse_down", "Next workspace", hl.dsp.focus({ workspace = "e+1" }))
bind("SUPER + mouse_up", "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))
