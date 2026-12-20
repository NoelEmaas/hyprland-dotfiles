local home = os.getenv("HOME")
local state = os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")

for module in pairs(package.loaded) do
  if module:match("^core%.") or module:match("^machine%.") or module:match("^user%.") then
    package.loaded[module] = nil
  end
end

package.path = home .. "/.config/hypr/?.lua;" .. package.path

local function optional(module)
  local ok, err = pcall(require, module)
  if not ok and not tostring(err):find("module '" .. module .. "' not found", 1, true) then
    error(err)
  end
end

require("core.monitors")
require("core.look")
require("core.input")
require("core.rules")
require("core.bindings")
require("core.gestures")
require("core.theme").apply(state .. "/theme/hyprland.lua")

for _, layer in ipairs({ "machine", "user" }) do
  for _, name in ipairs({ "monitors", "input", "looknfeel", "bindings", "autostart" }) do
    optional(layer .. "." .. name)
  end
end

require("core.double_rim").settle()
