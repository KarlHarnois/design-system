# 0023. Commit the generated files the Home Manager module reads

## Status
Accepted.

## Context
The Home Manager module read the Waybar, Hyprland and glossary files from the built
package while Nix evaluated the configuration. The package is a derivation per system,
so evaluating a configuration for aarch64-linux on x86_64-linux built the package for
aarch64-linux first. The build runs pnpm and cargo, and an x86_64 machine without an
aarch64 builder cannot run it, so `nix flake check` of a flake with hosts of both
systems failed.

## Decision
- `generated/` holds the build's `base16`, `glossary`, `hyprland` and `waybar`
  directories, committed. Their content is the same on every system.
- The flake exposes the directory as `lib.generated`, a source path that needs no build.
- The module's `designSystem.generated` option defaults to `lib.generated`, and the
  module reads and links every theme file from it. `designSystem.package` is renamed to
  `designSystem.generated`, so a configuration that sets it still evaluates.
- `pnpm generate` rebuilds the tokens and replaces `generated/`. The `generated` flake
  check fails when `generated/` differs from the package's build.

## Consequences
- A change to the tokens or the bar spec also commits the regenerated files.
- The module evaluates for any system without a build, and gives the same output as
  before on every system.
- Fonts come from nixpkgs, and the grid binary stays in the package, so both are still
  built for the target system.
