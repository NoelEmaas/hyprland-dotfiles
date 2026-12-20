local terminals = "(Alacritty|kitty|com\\.mitchellh\\.ghostty|foot|org\\.codeberg\\.dnkl\\.foot|wezterm)"
local browsers = "((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge|Vivaldi-stable|helium|[fF]irefox|zen|librewolf)"
local dialogs = "^(Open.*Files?|Open [Ff]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to (open|save).*|[Cc]hoose.*)"
local pip = { size = { 600, 338 }, keep_aspect_ratio = true, border_size = 0, float = true, pin = true, move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" } }

local function rule(match, options)
  options.match = type(match) == "string" and { class = match } or match
  hl.window_rule(options)
end

rule(".*", { suppress_event = "maximize" })
rule({ class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false }, { no_focus = true })

rule(terminals, { tag = "+terminal" })
rule(browsers, { tag = "+browser" })
rule({ tag = "browser" }, { tile = true })

rule("(xdg-desktop-portal-gtk|org\\.gnome\\.NautilusPreviewer|pavucontrol|org\\.pulseaudio\\.pavucontrol|blueman-manager|nm-connection-editor|org\\.gnome\\.Calculator)", { tag = "+floating" })
rule({ title = dialogs }, { tag = "+floating" })
rule({ tag = "floating" }, { float = true, center = true, size = { 875, 600 } })

rule({ title = "(Picture.?in.?[Pp]icture)" }, pip)
rule({ title = ".*is sharing.*" }, { workspace = "special silent" })
rule("(org\\.localsend\\.)?localsend(_app)?", { float = true, center = true, size = { 1100, 700 } })
rule({ tag = "noidle" }, { idle_inhibit = "always" })

hl.layer_rule({
  match = { namespace = "^(bar|panel-.*|linear|github|spotify|localsend|launcher|clipboard|overview|switcher|session|osd|notifications|wallpaper)$" },
  no_anim = true,
  animation = "none",
})
