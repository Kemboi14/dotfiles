{
  description = "nick's declarative user environment (Home Manager on Arch) + dev shell templates";

  inputs = {
    # Channel tarballs, not github: refs (the GitHub API is rate-limited from this host).
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    home-manager = {
      url = "https://github.com/nix-community/home-manager/archive/master.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "https://github.com/nix-community/nix-index-database/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-index-database,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      homeConfigurations.nick = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          nix-index-database.homeModules.nix-index
          ./home.nix
        ];
      };

      # First switch / recovery:  nix run ~/.config/home-manager -- switch --flake ~/.config/home-manager
      packages.${system}.default = home-manager.packages.${system}.default;

      # `nix flake init -t dev#<name>`, or just `devinit <name>`.
      templates = {
        rust = {
          path = ./templates/rust;
          description = "Rust stable with rust-analyzer, clippy, rustfmt";
        };
        go = {
          path = ./templates/go;
          description = "Go with gopls, golangci-lint, delve";
        };
        python = {
          path = ./templates/python;
          description = "Python with uv, ruff, pyright";
        };
        node = {
          path = ./templates/node;
          description = "Node.js 22 LTS with pnpm and the TS language server";
        };
        php = {
          path = ./templates/php;
          description = "PHP 8.4 + Composer + Node (Laravel-style apps)";
        };
        c = {
          path = ./templates/c;
          description = "C/C++ with clang-tools, cmake, ninja, gdb, valgrind";
        };
        infra = {
          path = ./templates/infra;
          description = "OpenTofu + Kubernetes + policy tooling";
        };
      };

      # treefmt roots at this flake (it is not its own git repo, so the default
      # .git-based root detection would climb far above it).
      formatter.${system} = pkgs.nixfmt-tree.override {
        settings.tree-root-file = "flake.lock";
      };

      # `nix flake check` on this repo also lints it.
      checks.${system}.lint =
        pkgs.runCommandLocal "lint"
          {
            nativeBuildInputs = [
              pkgs.statix
              pkgs.deadnix
            ];
          }
          ''
            cd ${self}
            statix check .
            deadnix --fail .
            touch $out
          '';
    };
}
