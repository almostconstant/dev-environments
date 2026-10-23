# Changelog

All notable changes to this project will be documented in this file.

The format is based on Keep a Changelog, and this project follows Semantic Versioning.

## [Unreleased]

### Added

- Added Neovim to the Monarch default shell and Home Manager module selection, with `EDITOR`/`VISUAL` defaulting to `nvim`.

### Fixed

- Isolated Monarch's Node.js, uv, Python, and CA selection on a security-fixed
  nixpkgs revision. Pi now runs on the selected Node.js instead of bundled Bun,
  and Monarch shells select the corrected CA bundle over inherited container
  settings. Added a live regression check for all 14 compromised eMudhra chains.
- Configured Linux Python shells for the realm's `nix-ld` shim so standalone
  manylinux executables installed by Python package managers can start.
- Wrapped the Neovim dev shell binary with the plugin runtime required by the Home Manager Neovim config so LSP configs are available when it shadows the Home Manager
  profile wrapper, and migrated the LSP setup to `vim.lsp.enable`.

### Removed

- Removed the optional nv shell, build check, and source input from Monarch;
  the default environment retains nv.
- Removed repository-tracked Beads state and project-local Git hook configuration while keeping the Beads CLI available through Nix shells.

## [0.3.0] - 2026-06-08

### Added

- Added the Monarch Alpha development environment under `environments/monarch`, including required agent-workspace tools, XDG state defaults, Home Manager wiring, and the `monarch-session-prepare` startup app.
- Documented the Monarch flake reference and integration contract.

## [0.2.0] - 2026-06-04

### Added

- Added `bubblewrap` and `iputils`/`ping` to the shared core shell package set.
- Added SQLite and DuckDB shared data shells and included them in the default environment.
- Added a dedicated `shared/git/gh.nix` module for GitHub CLI packaging and Home Manager configuration, including `GH_CONFIG_DIR=$XDG_STATE_HOME/gh`.
- Added a project-local pi extension at `.pi/extensions/block-commands.ts` to block configured shell commands, including default-blocking most `gh` usage, blocking destructive git push variants, blocking `terraform apply` and `terraform destroy`, and blocking `kubectl apply`.
- Added project-map guidance and a lightweight beads issue-tracking snippet to `AGENTS.md` that points agents to `bd prime` for current workflow context.

### Changed

- Updated the default environment baseline to NixOS/Home Manager 25.11 and split stable baseline packages from unstable tool packages.
- Refactored the default environment to remove duplicated tool environment setup.
- Refactored `.pi/extensions/block-commands.ts` for maintainability by centralizing command normalization, shared option stripping, and policy evaluation.
- `havn-session-prepare` no longer passes `--refresh` by default; enable it explicitly with `HAVN_HOME_MANAGER_REFRESH=1`.
- Replaced the vendored beads skill with lightweight `bd prime` guidance.

### Fixed

- Restored Home Manager Neovim activation compatibility on 25.11.

### Removed

- Removed the `afk` input, shared module, and default profile entry for now.

## [0.1.3] - 2026-04-27

### Added

- Added `less` to the shared `core` development shell package set.

### Fixed

- `devShells.default` now sources Home Manager `hm-session-vars.sh` from common profile paths when available, so variables like `EDITOR`/`CODEX_HOME` are present in interactive shell entry points (including havn flows) without login-shell workarounds.
- `devShells.default` and `devShells.pi` now apply non-overriding fallback exports for XDG/editor/AI variables when Home Manager session files are absent.
- Removed default `PI_PACKAGE_DIR` exports so `pi` can resolve its bundled package metadata from the installed package path instead of failing on missing `~/.local/state/pi/packages/package.json`.
- `devShells.default` and `devShells.codex` now create `CODEX_HOME` (and related XDG state directories) on shell entry so `codex` does not fail when the configured home path is missing.
- `devShells.claude`, `devShells.copilot`, and `devShells.pi` now ensure their configured state/cache directories exist on shell entry to avoid missing-path startup failures when Home Manager activation did not pre-create them.

## [0.1.2] - 2026-04-24

### Changed

- Updated Home Manager Neovim and Git module options to current keys to remove deprecation warnings.
- Pinned Home Manager defaults for `programs.neovim.withRuby`, `programs.neovim.withPython3`, and `programs.git.signing.format` to preserve current behavior.
- Added `EDITOR=nvim` and `VISUAL=nvim` to shared shell session variables.

### Fixed

- `havn-session-prepare` now supports `HAVN_HOME_MANAGER_REFRESH` as an explicit refresh override while keeping refresh enabled by default for nested Home Manager builds.
- Documented refresh behavior and override controls for `havn-session-prepare` in `environments/default/README.md`.

## [0.1.1] - 2026-04-23

### Added

- Home Manager session variable defaults for AI CLIs to use XDG paths in the default environment:
  - `CODEX_HOME=$XDG_STATE_HOME/codex`
  - `CLAUDE_CONFIG_DIR=$XDG_STATE_HOME/claude`
  - `COPILOT_HOME=$XDG_STATE_HOME/copilot`
  - `COPILOT_CACHE_HOME=$XDG_CACHE_HOME/copilot`
  - `PI_CODING_AGENT_DIR=$XDG_STATE_HOME/pi/agent`
  - `PI_PACKAGE_DIR=$XDG_STATE_HOME/pi/packages`

## [0.1.0] - 2026-04-22

### Added

- Initial tagged release for the repository.
- Composable Nix dev environments under `environments/default` and shared modules under `shared/`.
- Home Manager assembly for the default environment.
- Optional `apps.<system>.havn-session-prepare` startup hook for havn sessions.
- Repository maintenance scripts and documented validation workflow.

[Unreleased]: https://codeberg.org/almostconstant/dev-environments/compare/v0.3.0...main
[0.3.0]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.3.0
[0.2.0]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.2.0
[0.1.3]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.3
[0.1.2]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.2
[0.1.1]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.1
[0.1.0]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.0
