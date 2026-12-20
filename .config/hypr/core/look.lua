hl.config({
  general = {
    gaps_in = 8,
    gaps_out = 16,
    border_size = 1,
    resize_on_border = true,
    extend_border_grab_area = 8,
    hover_icon_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
  },
  decoration = {
    rounding = 12,
    rounding_power = 2,
    shadow = { enabled = true, range = 28, render_power = 3, offset = "0 10" },
    blur = { enabled = false },
  },
  group = {
    groupbar = {
      font_size = 12,
      font_family = "Inter",
      height = 22,
      gaps_in = 5,
      gaps_out = 0,
      indicator_height = 1,
      gradients = true,
    },
  },
  animations = { enabled = true },
  dwindle = { preserve_split = true, force_split = 2 },
  scrolling = { column_width = 0.49 },
  master = { new_status = "master" },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    background_color = "rgb(000000)",
    disable_scale_notification = true,
    focus_on_activate = true,
    anr_missed_pings = 3,
    on_focus_under_fullscreen = 1,
    vrr = 0,
    allow_session_lock_restore = true,
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
  },
  cursor = { hide_on_key_press = true, warp_on_change_workspace = 1 },
  render = { cm_auto_hdr = 0 },
  binds = { hide_special_on_workspace_change = true },
  xwayland = { force_zero_scaling = true },
  ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.curve("glide", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("settle", { type = "bezier", points = { { 0.32, 1.22 }, { 0.62, 1 } } })
hl.curve("easeOutQuart", { type = "bezier", points = { { 0.25, 1 }, { 0.5, 1 } } })
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "glide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "settle", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.8, bezier = "easeOutQuart", style = "popin 94%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "settle" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.2, bezier = "glide" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.4, bezier = "easeOutQuart" })
hl.animation({ leaf = "fadeSwitch", enabled = false })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "glide" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.05, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3.2, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.2, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.43, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.11, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4.2, bezier = "glide", style = "slidefade 12%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "glide", style = "slidefadevert 20%" })
hl.animation({ leaf = "monitorAdded", enabled = false })
