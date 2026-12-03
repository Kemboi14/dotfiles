# User environment for nick on Arch. Pacman still owns the system, the desktop
# (Hyprland, waybar, kitty…) and the dotfiles in ~/.dotfiles; this file owns the
# Nix side: dev tooling, direnv, the nix registry and garbage collection.
#
#   hms            rebuild and switch (nh home switch, with a diff)
#   hmu            update flake inputs, then switch
#   devinit <t>    new project dev shell from ./templates
{ config, pkgs, ... }:
let
  flakeDir = "${config.home.homeDirectory}/.config/home-manager";
  # The exact tarball nixpkgs is locked to, so the registry pin is portable in
  # other flakes' lock files (a store path would not be).
  nixpkgsLocked = (builtins.fromJSON (builtins.readFile ./flake.lock)).nodes.nixpkgs.locked;
in
{
  home.username = "nick";
  home.homeDirectory = "/home/nick";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    # Nix workflow
    nix-output-monitor # nom: readable build logs
    nvd # diff two generations
    nix-tree # what pulls in what
    nixd # Nix language server
    nixfmt
    statix
    deadnix
    nurl # generate fetcher calls from a URL
    nix-init # generate a package from a URL

    # General dev
    just
    watchexec
    hyperfine
    tokei
    shellcheck
    shfmt
    lazygit
    delta
    taplo # TOML LSP/formatter
    yaml-language-server
    bash-language-server
    lua-language-server
    stylua

    # Build speed: compiler cache + fast linker (wired up in ~/.cargo/config.toml)
    sccache
    mold
  ];

  # Rust: cache compiled crates across every project and link with mold.
  # Project .cargo/config.toml or RUSTFLAGS still override this.
  home.file.".cargo/config.toml".text = ''
    [build]
    rustc-wrapper = "${pkgs.sccache}/bin/sccache"

    [target.x86_64-unknown-linux-gnu]
    rustflags = ["-C", "link-arg=-fuse-ld=mold", "-C", "link-arg=-B${pkgs.mold}/bin"]
  '';
  home.sessionVariables.SCCACHE_CACHE_SIZE = "20G";

  # Same nixpkgs everywhere: `nix shell nixpkgs#foo`, `nix-shell -p foo`, new
  # flake locks. Nothing is re-downloaded and everything matches what is installed.
  nix = {
    package = pkgs.nix; # only used to validate nix.conf; /usr/bin/nix stays the client
    registry = {
      nixpkgs.to = nixpkgsLocked;
      dev.to = {
        type = "path";
        path = flakeDir;
      };
    };
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      nix-path = [ "nixpkgs=flake:nixpkgs" ];
      warn-dirty = false;
      connect-timeout = 5;
    };
  };

  # direnv + nix-direnv: `use flake` is cached and its shell is GC-rooted, so
  # entering a project is instant and survives garbage collection.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global = {
      hide_env_diff = true;
      warn_timeout = "1m";
    };
  };

  # `, cowsay hi` runs any program without installing it; `nix-locate` finds files.
  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;

  programs.nh = {
    enable = true;
    homeFlake = flakeDir;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 5 --keep-since 14d";
    };
  };

  # Global git ignores for Nix artifacts (git reads ~/.config/git/ignore by default).
  xdg.configFile."git/ignore".text = ''
    **/.claude/settings.local.json
    .direnv/
    result
    result-*
  '';

  # fish is configured in ~/.dotfiles, so HM writes no fish config itself; this
  # one file wires up what HM installs.
  xdg.configFile."fish/conf.d/nix.fish".text = ''
    set -gx NH_HOME_FLAKE ${flakeDir}
    if status is-interactive
        abbr -a hms 'nh home switch'
        abbr -a hmu 'nh home switch --update'
        abbr -a hmd 'nvd diff (ls -d1v ~/.local/state/nix/profiles/home-manager-*-link | tail -2)'
        abbr -a nd 'nix develop -c fish'
        abbr -a ns 'nix shell nixpkgs#'
        abbr -a nsr 'nix search nixpkgs'

        # Unknown command: say which package has it and how to run it now.
        function fish_command_not_found
            set -l attrs (${config.programs.nix-index.package}/bin/nix-locate --minimal --no-group --type x --type s --whole-name --at-root "/bin/$argv[1]" 2>/dev/null)
            if test (count $attrs) -eq 0
                __fish_default_command_not_found_handler $argv
                return
            end
            printf '%s: not installed. Run it once with:  , %s\n' $argv[1] "$argv"
            printf '  or add it to home.nix:  %s\n' (string join ', ' (string replace -r '\.out$' "" $attrs))
        end
    end
  '';

  systemd.user.startServices = "sd-switch";

  news.display = "silent";
}
