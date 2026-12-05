#!/usr/bin/env bash
# Rebuild this Arch + Hyprland setup on a fresh machine.
# On a new Arch install (as your normal user, with sudo):
#   curl -fsSL https://raw.githubusercontent.com/Kemboi14/dotfiles/main/.config/packages/bootstrap.sh | bash
# Safe to re-run: every step skips what is already done.
set -euo pipefail

REPO=https://github.com/Kemboi14/dotfiles.git
GITDIR=$HOME/.dotfiles
PKG=$HOME/.config/packages
say() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
dot() { git --git-dir="$GITDIR" --work-tree="$HOME" "$@"; }

[[ $EUID -eq 0 ]] && { echo "Run as your normal user, not root."; exit 1; }
command -v pacman >/dev/null || { echo "This script is for Arch Linux."; exit 1; }

say "Base tools"
sudo pacman -Syu --needed --noconfirm git base-devel curl

say "Chaotic-AUR repo"
if ! grep -q '^\[chaotic-aur\]' /etc/pacman.conf; then
  sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
  sudo pacman-key --lsign-key 3056513887B78AEB
  sudo pacman -U --noconfirm \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
  printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' | sudo tee -a /etc/pacman.conf >/dev/null
  sudo pacman -Sy
fi

say "Dotfiles"
if [[ ! -d $GITDIR ]]; then
  git clone --bare "$REPO" "$GITDIR"
  dot config status.showUntrackedFiles no
  if ! dot checkout 2>/dev/null; then
    backup=$HOME/.dotfiles-backup-$(date +%s)
    echo "Moving clashing files to $backup"
    dot checkout 2>&1 | awk '/^\s+\S/{print $1}' | while read -r f; do
      mkdir -p "$backup/$(dirname "$f")"; mv "$HOME/$f" "$backup/$f"
    done
    dot checkout
  fi
else
  dot pull --ff-only || echo "dotfiles: pull skipped (local changes?)"
fi

install_list() {  # install what is still available, report what is not
  local file=$1; shift
  [[ -s $file ]] || return 0
  local avail missing
  avail=$(comm -12 <(sort -u "$file") <(pacman -Slq | sort -u))
  missing=$(comm -23 <(sort -u "$file") <(pacman -Slq | sort -u))
  [[ -n $avail ]] && sudo pacman -S --needed --noconfirm $avail
  [[ -n $missing ]] && echo "Not in any repo (skipped): $missing"
  return 0
}

say "Pacman packages"
install_list "$PKG/pacman.txt"
install_list "$PKG/chaotic-aur.txt"

say "AUR packages"
if [[ -s $PKG/aur.txt ]]; then
  if ! command -v yay >/dev/null; then
    sudo pacman -S --needed --noconfirm yay 2>/dev/null || {
      t=$(mktemp -d); git clone https://aur.archlinux.org/yay-bin.git "$t/yay"
      (cd "$t/yay" && makepkg -si --noconfirm); rm -rf "$t"; }
  fi
  yay -S --needed --noconfirm - < "$PKG/aur.txt" || echo "Some AUR packages failed; retry: yay -S --needed - < $PKG/aur.txt"
fi

say "npm globals"
[[ -s $PKG/npm-global.txt ]] && command -v npm >/dev/null && \
  xargs -a "$PKG/npm-global.txt" sudo npm install -g || true

say "Services"
while read -r u; do sudo systemctl enable "$u" 2>/dev/null || echo "skip: $u"; done < "$PKG/services-system.txt"
while read -r u; do systemctl --user enable "$u" 2>/dev/null || echo "skip (user): $u"; done < "$PKG/services-user.txt"
sudo usermod -aG nix-users "$USER" 2>/dev/null || true

say "Home Manager (Nix dev tools)"
if command -v nix >/dev/null; then
  sudo systemctl enable --now nix-daemon.socket
  # new group membership only applies after re-login, so run under sg
  sg nix-users -c "NIX_CONFIG='experimental-features = nix-command flakes' nix run home-manager/master -- \
    switch -b hm-backup --flake '$HOME/.config/home-manager#$USER'" \
    || echo "Home Manager failed; after re-login run: nix run home-manager/master -- switch --flake ~/.config/home-manager#$USER"
fi

say "Theme"
[[ -x $HOME/.local/bin/raw-theme ]] && "$HOME/.local/bin/raw-theme" >/dev/null 2>&1 || true

say "Done. Reboot, then log in to Hyprland from SDDM."
echo "Not restored by this script: ~/Pictures/Wallpapers, project repos, browser logins, SSH/GPG keys."
