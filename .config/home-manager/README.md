# home-manager

Declarative user environment for this Arch machine, the NixOS way: pacman owns
the system and the desktop; this flake owns the Nix side (dev tools, direnv,
the nix registry, garbage collection) and the dev shell templates.

| Command | Does |
| --- | --- |
| `hms` | rebuild and switch (`nh home switch`), with a package diff |
| `hmu` | update flake inputs, then switch |
| `hmd` | diff the last two generations |
| `devinit <rust\|go\|python\|node\|php\|c\|infra>` | new dev shell here (flake + `.envrc`) |
| `, <cmd>` | run any program from nixpkgs once, without installing it |
| `ns<Tab>pkg` | `nix shell nixpkgs#pkg` |
| Super+Alt+Return | throwaway nix shell: type package names |
| Super+Ctrl+Return | edit `home.nix` |

- `nixpkgs` in the registry, `nix-shell -p` and new project locks all resolve
  to the nixpkgs revision pinned in `flake.lock`, so they cost no download.
- `nh clean user` runs weekly (keeps 5 generations and anything newer than 14 days).
  nix-direnv shells are GC roots and survive it.
- An unknown command in fish names the package that provides it.
- To roll back: `home-manager generations`, then run that generation's `activate`.

First install or recovery:

    nix run ~/.config/home-manager -- switch -b bak --flake ~/.config/home-manager#nick

## Optional, needs root

These settings are daemon-only and are ignored in the user `nix.conf`. Add them
to `/etc/nix/nix.conf`, then run `sudo systemctl restart nix-daemon`:

    trusted-users = root nick
    auto-optimise-store = true
    keep-outputs = true
    keep-derivations = true
    max-jobs = auto
