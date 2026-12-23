{
  description = "Standalone WPE WebKit package for Nix";

  nixConfig = {
    extra-substituters = [ "https://nix-wpewebkit.cachix.org" ];
    extra-trusted-public-keys = [
      "nix-wpewebkit.cachix.org-1:t51CNbWbL4CpNmHMzOu+S1+vBTa6g7zq6aoLT7kNQCw="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      overlay = import ./overlay.nix;

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              overlays = [ overlay ];
            }
          )
        );
    in
    {
      overlays.default = overlay;

      packages = forAllSystems (pkgs: {
        wpewebkit = pkgs.wpewebkit;
        default = pkgs.wpewebkit;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            cachix
            nixfmt
          ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
