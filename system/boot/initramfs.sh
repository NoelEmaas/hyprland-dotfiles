# shellcheck shell=bash
initramfs_generator() {
  if command -v mkinitcpio >/dev/null && compgen -G '/etc/mkinitcpio.d/*.preset' >/dev/null; then
    echo mkinitcpio
  elif command -v dracut >/dev/null; then
    echo dracut
  elif command -v booster >/dev/null; then
    echo booster
  fi
}

mkinitcpio_hooks() {
  bash -c 'source /etc/mkinitcpio.conf; for file in /etc/mkinitcpio.conf.d/*.conf; do [[ -r $file ]] && source "$file"; done; echo " ${HOOKS[*]} "' 2>/dev/null || true
}

plymouth_ready() {
  local generator=$1
  case $generator in
    mkinitcpio)
      if [[ $(mkinitcpio_hooks) != *" plymouth "* ]]; then
        echo "Plymouth isn't in the initramfs: add plymouth to HOOKS in /etc/mkinitcpio.conf (after udev or systemd, before encrypt or sd-encrypt), then run this again." >&2
        return 1
      fi
      ;;
    dracut) ;;
    booster)
      echo "booster images don't include Plymouth; switch to mkinitcpio or dracut to see this theme at boot." >&2
      return 1
      ;;
    *)
      echo "No initramfs generator found (mkinitcpio or dracut)." >&2
      return 1
      ;;
  esac
  if ! grep -qw splash /proc/cmdline; then
    echo "The kernel command line has no 'splash': add it to your boot loader's entry so Plymouth shows." >&2
  fi
}

rebuild_initramfs() {
  local generator=$1
  echo "Rebuilding the initramfs with $generator (takes a minute)..."
  case $generator in
    mkinitcpio) mkinitcpio -P ;;
    dracut) dracut --regenerate-all --force ;;
  esac
}
