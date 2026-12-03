#!/usr/bin/env bash
# Root-only performance tweaks Home Manager can't make. Safe to run twice.
#   sudo ~/.config/home-manager/system/tune.sh
# Already fine on this laptop (left alone): power profile = performance,
# thermald, systemd-oomd, zram swap with swappiness 180, btrfs zstd + discard=async.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }

# 1. Nix builds one derivation at a time by default (max-jobs = 1). Use all cores.
conf=/etc/nix/nix.conf
if ! grep -q '^max-jobs' "$conf"; then
  printf '\n# Build derivations in parallel\nmax-jobs = auto\ncores = 0\nauto-optimise-store = true\n' >>"$conf"
  systemctl restart nix-daemon
  echo "nix: max-jobs=auto, auto-optimise-store on"
fi

# 2. btrfs: stop writing access times on every file read (relatime -> noatime).
#    Fewer metadata writes; matters with snapshots. Takes effect on remount/reboot.
if grep -q 'btrfs.*relatime' /etc/fstab; then
  cp /etc/fstab "/etc/fstab.bak.$(date +%s)"
  sed -i '/btrfs/s/relatime/noatime/' /etc/fstab
  findmnt --verify --tab-file /etc/fstab >/dev/null && echo "fstab: noatime set (backup saved)"
  for m in / /home /var/log /var/cache/pacman/pkg; do mount -o remount,noatime "$m"; done
fi
echo done
