# Your own settings

Nothing you change needs to touch the repository:

- `~/.config/hypr/user/*.lua`: `monitors.lua`, `input.lua`, `looknfeel.lua`,
  `bindings.lua`, `autostart.lua`. Each is optional and loaded after the defaults and the
  machine's own files.
- `~/.config/quickshell/settings.local.json`: merged over `settings.json` and the machine
  settings. Objects merge, lists replace. For example:

```json
{
  "terminal": "foot",
  "bar": { "right": ["audio", "network", "bluetooth", "bell", "power", "profile"] },
  "weather": { "latitude": 52.52, "longitude": 13.41, "name": "Berlin", "units": "metric" },
  "linear": { "statuses": ["Todo", "In Progress"] },
  "localsend": { "alias": "desk", "destination": "~/Downloads" },
  "session": { "hidden": ["logout"] }
}
```

Bar widgets: `logo`, `workspaces`, `app`, `divider`, `music`, `clock`, `weather`, `notch`,
`audio`, `monitor`, `network`, `bluetooth`, `bell`, `power`, `profile`. Other keys:
`workspaces` (dots always shown), `animations`, `browser`, `clock.compact`,
`notch.width` (a gap in the centre for a notched screen).

Without `weather.latitude` and `weather.longitude`, the weather finds your location from
your IP address through ipinfo.io once a day.

## Machine settings

`machines/<name>/` holds what differs between machines: `quickshell/settings.json` (linked
as `~/.config/quickshell/settings.machine.json`) and, optionally, `hypr/*.lua` (linked as
`~/.config/hypr/machine/`, same file names as `user/`). `mac` is for notched MacBooks
(14 and 16 inch Pro, M2 Air), `pc` for everything else. Change it with
`./install.sh --machine NAME`.

## Environment

`~/.config/uwsm/env` sets the session's environment variables (cursor, Qt and toolkit
backends, `~/scripts` on `PATH`). Changes apply from the next login.

## Idle and locking

The screen locks after 5 minutes idle and turns off 30 seconds later; the machine locks
before it sleeps. **Stay awake** (in the profile menu, the launcher's toggles, or
Super + Ctrl + I) holds off idle locking and sleep until you turn it off or log out. If
the shell isn't running when it needs to lock, `hyprlock` locks instead, in the theme's
colours.
