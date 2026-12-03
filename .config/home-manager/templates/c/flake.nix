{
  description = "C/C++ dev shell";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            clang-tools # clangd, clang-format, clang-tidy
            cmake
            ninja
            pkg-config
            gdb
            valgrind
            bear # compile_commands.json for make-based projects
          ];
          # clangd finds headers through compile_commands.json
          CMAKE_EXPORT_COMPILE_COMMANDS = "1";
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
