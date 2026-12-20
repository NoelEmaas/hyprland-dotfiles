local data = os.getenv("GREETER_DATA") or "/usr/local/share/desktop/login"

hl.config({
  input = {
    kb_layout = os.getenv("GREETER_XKB_LAYOUT") or "us",
    kb_variant = os.getenv("GREETER_XKB_VARIANT") or "",
    kb_options = "",
  },

  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    background_color = "rgb(000000)",
    force_default_wallpaper = 0,
    disable_watchdog_warning = true,
  },

  animations = {
    enabled = false,
  },

  cursor = {
    invisible = true,
    inactive_timeout = 3,
    hide_on_key_press = true,
  },

  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
})

hl.on("hyprland.start", function()
  hl.exec_cmd("qs -p " .. data .. "/ui; hyprctl dispatch 'hl.dsp.exit()'")
end)
