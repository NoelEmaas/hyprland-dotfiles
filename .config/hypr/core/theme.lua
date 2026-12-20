local double_rim = require("core.double_rim")

local M = {}

local function exists(path)
  local file = io.open(path, "r")
  if file then
    file:close()
  end
  return file ~= nil
end

function M.apply(path)
  if not exists(path) then
    return
  end
  local colours = dofile(path)
  if type(colours) ~= "table" then
    error(path .. " must return a table of colours")
  end

  hl.config({
    general = { col = { active_border = colours.active_border, inactive_border = colours.inactive_border } },
    group = { col = { border_active = colours.active_border, border_inactive = colours.inactive_border } },
    decoration = { shadow = { color = colours.shadow, color_inactive = colours.shadow_inactive } },
  })

  if colours.rim then
    double_rim.apply(colours.rim)
  end
end

return M
