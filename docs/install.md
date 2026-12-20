# Install

## Requirements

- **Arch Linux, or an Arch-based distribution.** The installer stops on a system without
  pacman.
- **An up-to-date system.** The installer doesn't update it, and it needs Hyprland 0.57 or
  newer, so run `sudo pacman -Syu` (or your distribution's update tool) first.
- **Your own user account with sudo.** Run the installer as yourself, not as root: it asks
  for your password to install packages and turn on services.
- **git** to clone the repository, and an internet connection for the packages.
- **A graphics driver that runs Wayland.** Hyprland needs working GPU acceleration. With an
  NVIDIA card, set up its driver first, as the Hyprland wiki describes.
- **A PC or an Apple Silicon MacBook.** Desktops and laptops on x86_64 use the `pc`
  settings. MacBooks running Asahi Linux use the `mac` settings, laid out around the notch.
  On ARM, the few packages that aren't built for it are skipped.

Every package comes from Arch's official repositories, so no AUR helper is needed.

## Get it

```bash
git clone https://github.com/NoelEmaas/hyprland-dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

## What the installer does

1. Installs the packages from `packages.txt` that are missing, with pacman (it asks before
   replacing conflicting packages, such as `pulseaudio` with `pipewire-pulse`, and skips
   packages your architecture doesn't have). It doesn't update the system, so update it
   first with your usual tool. Hyprland 0.57 or newer is required.
2. Moves any file it would replace to `~/.local/state/dotfiles/backups/<time>/`.
3. Links the configuration into your home folder with GNU Stow.
4. Links the settings for your machine (`machines/pc` or `machines/mac`, detected once and
   remembered).
5. Enables the user services that start the shell, idle and lock handling, clipboard
   history, the polkit agent, power key handling and LocalSend with your session.
6. Turns on NetworkManager, Bluetooth and power-profiles-daemon, unless something else
   already runs your network or power.
7. Switches to the theme (the current one on later runs).
8. Sets up the login screen when the system has none yet, and makes the system boot to
   it, so a fresh Arch install boots straight into it. A login screen you already have is
   left alone, and so is a console that logs you in automatically on tty1.

When it finishes it tells you what to do next: reboot, log out and pick Hyprland
(uwsm-managed), or run `uwsm start hyprland` from the console. The desktop runs under uwsm:
environment variables live in `~/.config/uwsm/env`.

If `systemd-networkd`, `iwd` or another service runs your network, the Wi-Fi panel stays
empty until you hand it to NetworkManager:

```bash
sudo systemctl disable --now systemd-networkd iwd
sudo systemctl enable --now NetworkManager
```

## Options

| Option | |
|---|---|
| `--theme dark\|light` | Theme to switch to (default: the current one, or dark) |
| `--machine pc\|mac` | Machine settings, when detection picks the wrong one (remembered) |
| `--no-packages` | Skip installing packages |
| `--no-login` | Leave the login screen as it is |
| `--double-rim` | Also install the build tools and build the [double-rim window border plugin](double-rim.md) |
| `--dry-run` | Show what would happen, change nothing |

## Updating

```bash
cd ~/.dotfiles
git pull
./install.sh
```

Running the installer again is safe: it links new files, drops links to removed ones,
keeps your machine and theme, and leaves your own settings alone. Machine settings are
links into the repository, so they update with `git pull`.

## Removing it

| Command | |
|---|---|
| `./uninstall.sh` | Turns off the services the installer turned on, removes the login screen (and turns greetd off if the installer turned it on), and takes the links and the rendered theme files away |
| `./uninstall.sh --restore` | Also puts back the files the installs replaced, as they were before the first one |
| `./uninstall.sh --purge` | Also deletes panel data and saved keys (Linear, Spotify, GitHub, clipboard) and the installer's records and backups, after listing them |
