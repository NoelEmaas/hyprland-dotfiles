# Themes

```bash
~/scripts/theme-set.sh light
~/scripts/background.sh next
```

A theme is a folder in `.config/themes/` with a `theme.json` and a `backgrounds/` folder.
Switching renders every file in `templates/` (Hyprland, hyprlock, foot, ghostty, kitty,
alacritty, Qt, app icons) from `theme.json` into `~/.local/state/theme/` and reloads the
shell. If a template refers to a key the theme lacks, nothing is switched. GTK apps get
Adwaita or Adwaita-dark by the theme's `mode`; Qt apps get the theme's colours through
qt6ct (`~/.config/qt6ct/qt6ct.conf` is linked to the rendered one unless you have your
own). Templates can use `{{key}}`, `{{key:bare}}` (no `#`) and `{{state}}` (the folder
they are rendered into). To make a
new theme, copy a folder, change the colours, and run `theme-set.sh` with its name.
