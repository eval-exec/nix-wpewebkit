# nix-wpewebkit

Standalone `wpewebkit` package for Nix, with optional binary cache publishing via Cachix.

## Build locally

```bash
nix build .#wpewebkit
```

## Use as a flake input

```nix
{
  inputs.nix-wpewebkit.url = "github:eval-exec/nix-wpewebkit";

  outputs = { self, nixpkgs, nix-wpewebkit, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ({ pkgs, ... }: {
          nixpkgs.overlays = [ nix-wpewebkit.overlays.default ];
          environment.systemPackages = [ pkgs.wpewebkit ];
        })
      ];
    };
  };
}
```

## Binary cache (Cachix)

Builds on `main` are pushed to the `nix-wpe-webkit` Cachix cache by `.github/workflows/ci.yml` (PRs only read from it).

The cache is configured via `nixConfig` in `flake.nix`, so building the flake directly can substitute from it (accept the flake config when prompted, or pass `--accept-flake-config`):

```bash
nix build github:eval-exec/nix-wpewebkit#wpewebkit
```

As a flake input, the input's `nixConfig` is not applied automatically; enable the cache yourself with:

```bash
cachix use nix-wpe-webkit
```

If the exact derivation is already built in the cache, users download binaries instead of building locally.
