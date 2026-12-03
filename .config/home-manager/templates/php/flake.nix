{
  description = "PHP dev shell (Composer + Node for front-end assets)";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          php = pkgs.php84.buildEnv {
            extensions =
              { enabled, all }:
              enabled
              ++ (with all; [
                xdebug
                redis
                pdo_pgsql
                intl
              ]);
            extraConfig = ''
              memory_limit = 1G
              xdebug.mode = debug,develop
              xdebug.start_with_request = trigger
            '';
          };
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              php
              php.packages.composer
              pkgs.phpactor
              pkgs.nodejs_22
              pkgs.sqlite
            ];
            shellHook = ''
              export PATH="$PWD/vendor/bin:$PWD/node_modules/.bin:$PATH"
            '';
          };
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
