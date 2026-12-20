# Layout

The repository mirrors your home folder:

| Path | What it is |
|---|---|
| `.config/hypr/` | Hyprland (Lua): `hyprland.lua` loads `core/`, then `machine/`, then your own `user/` files |
| `.config/systemd/user/` | The services that start the shell and helpers with the session |
| `.config/uwsm/` | The session's environment variables |
| `.config/quickshell/` | The shell: `bar/`, `panels/`, `services/`, shared `ui/` and `core/` |
| `.config/themes/` | `dark/`, `light/` (a `theme.json` and backgrounds each), `templates/` |
| `.config/foot/` | Terminal |
| `scripts/` | Helpers the desktop calls, linked to `~/scripts` |
| `machines/` | Per-machine settings, linked by the installer for the machine in use |
| `system/` | Optional login and boot screens (need root) |
| `plugins/` | The double-rim border plugin's patch and build script |
| `lib/` | Shared code for the installer scripts, kept in the clone and never linked |
