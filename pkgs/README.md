# pkgs

## Purpose

Own packages, added to nixpkgs as overlay in `flake.nix` (also `nix build .#dangerzone`).

## How it works

- `dangerzone`: Dangerzone built from the source release (no package in nixpkgs).
- `gogrepoc`: wrapper around the single Python script with its dependencies (no package in nixpkgs).
- `hyprgrass`: the hyprgrass commit pinned upstream for Hyprland 0.56.2 (builds against 0.57.2), remove it once the nixpkgs version builds.
- Sources come from the flake inputs `dangerzone`, `gogrepoc-src`, `hyprgrass-src` and `wf-touch-src`, the hashes are in `flake.lock`.

## Contents

| Path | Description |
|---|---|
| [`dangerzone/`](dangerzone/README.md) | Dangerzone built from source. |
| [`gogrepoc/`](gogrepoc/README.md) | gogrepoc, downloads and updates the GOG installers of an account. |
| [`hyprgrass/`](hyprgrass/README.md) | hyprgrass (touch gestures for Hyprland) at the commit upstream pins for Hyprland 0.56.2; it also builds against 0.57.2, the nixpkgs version does not. |
| `default.nix` | Overlay that adds the own packages (sources are flake inputs) and overrides of nixpkgs packages ([`docs/workarounds.md`](../docs/workarounds.md)). |
| `images.json` | Container images with digest, the only pins outside of `flake.lock`. |
| `update-images.nix` | `nix run .#update-images` updates `images.json`, `--check` only compares. |
