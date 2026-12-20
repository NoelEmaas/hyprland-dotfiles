local M = {}

local plugin = (os.getenv("HOME") or "") .. "/.local/lib/hyprland-plugins/borders-plus-plus.so"
local wanted = false

local function exists(path)
  local file = io.open(path, "r")
  if not file then
    return false
  end
  file:close()
  return true
end

local function loaded()
  return hl.get_config("plugin.borders_plus_plus.add_borders") ~= nil
end

local function load()
  if not exists(plugin) then
    return false
  end
  pcall(hl.plugin.load, plugin)
  return loaded()
end

function M.apply(colours)
  wanted = true
  if not load() then
    return
  end

  local lit = { colors = { colours.lit_top, colours.lit_bottom }, angle = 90 }

  hl.config({
    general = {
      border_size = 0,
      col = { active_border = lit, inactive_border = colours.unlit },
    },
    group = {
      col = { border_active = lit, border_inactive = colours.unlit },
    },
    plugin = {
      borders_plus_plus = {
        add_borders = 2,
        inner_border_size = 1,
        natural_rounding = false,
        border_size_1 = 3,
        border_size_2 = 1,
        col = { border_1 = colours.channel, border_2 = colours.rim },
      },
    },
  })
end

function M.settle()
  if not wanted and loaded() then
    hl.config({ plugin = { borders_plus_plus = { add_borders = 0, inner_border_size = 0 } } })
  end
  wanted = false
end

return M
