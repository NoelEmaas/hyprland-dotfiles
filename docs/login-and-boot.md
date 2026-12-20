# Login and boot screens

Both need root, back up what they replace, and show from the next boot. On a system with
no login screen, `./install.sh` sets up the login screen for you (and enables greetd and
`graphical.target`); `./uninstall.sh` undoes it.

```bash
sudo bash system/login/install.sh                 # login screen (greetd)
sudo bash system/login/install.sh --assets        # after changing theme, wallpaper or ~/.face
sudo bash system/login/install.sh --no-autologin  # show the login screen at boot
sudo bash system/login/install.sh --autologin
sudo bash system/login/install.sh --remove        # restore the greetd config from before
sudo systemctl enable greetd                      # only if greetd isn't your display manager yet
sudo systemctl set-default graphical.target       # only if the system boots to the console

sudo bash system/boot/install.sh                  # disk unlock screen (Plymouth)
sudo bash system/boot/install.sh --remove
```

The boot screen needs `plymouth` in your initramfs hooks and `splash` on the kernel
command line; the installer tells you if either is missing. If it ever shows nothing,
press Esc for the text prompt.
