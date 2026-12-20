# Monitors

Hyprland uses every monitor at its preferred mode and scale. For your own rules, add
`~/.config/hypr/user/monitors.lua` or `looknfeel.lua`. For example, a scrolling layout that
runs downwards on one portrait monitor:

```lua
hl.workspace_rule({ workspace = "m[desc:HKC OVERSEAS LIMITED HKC-M27G4F]", layout = "scrolling", layout_opts = { direction = "down" } })
```

`hyprctl monitors` shows each monitor's description.

## External monitors

Brightness for external monitors goes over DDC/CI with `ddcutil`, which loads the `i2c-dev`
module and gives the signed-in user access after a reboot. Turn DDC/CI on in the monitor's
own menu if brightness stays greyed out.
