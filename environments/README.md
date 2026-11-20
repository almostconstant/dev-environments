# environments

Environment entrypoints as self-contained flakes.

## Structure

Current entrypoints:

- `default/` — broad default development environment.
- `monarch/` — Monarch Alpha agent-workspace environment with `monarch-session-prepare`.
- `squire/` — minimal realm tools and coding agents; no Home Manager or project toolchains.
  See [its README](squire/README.md) for separately installed prerequisites.

Each environment directory (for example `default/`) should contain:

- `flake.nix` / `flake.lock`
- `default.nix` (composed shell membership)
- optional `home.nix` and `home-modules.nix`

## Creating a new environment

1. Create `environments/<name>/`.
2. Add `flake.nix`. Import shared modules when needed, for example:

```nix
(inputs.import-tree.matchNot ".*flake.*" ../../shared)
```

3. Add `default.nix` with explicit composition. When composing named shared
   shells, use a `defaultProfile` list and a missing-shell guard.
4. Generate lock files:

```bash
./scripts/lock-environments.sh
```

5. Validate:

```bash
nix flake check ./environments/<name>
```
