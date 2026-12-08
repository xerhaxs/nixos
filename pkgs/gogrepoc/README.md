# gogrepoc

## Purpose

gogrepoc: downloads and updates the installers of the GOG games of an account.

## How it works

- A wrapper runs `gogrepoc.py` from the flake input `gogrepoc-src` with a Python that has its dependencies.
- gogrepoc keeps `gog-token.dat`, `gog-manifest.dat` and its log in the working directory.

## Contents

| Path | Description |
|---|---|
| `package.nix` | Package definition. |

## Notes

- Update: `nix flake update gogrepoc-src`.
- Used by `nixosModules/server/game/gogrepoc.nix`.
