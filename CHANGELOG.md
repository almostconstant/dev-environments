# Changelog

All notable changes to this project will be documented in this file.

The format is based on Keep a Changelog, and this project follows Semantic Versioning.

## [Unreleased]

## [0.5.0] - 2026-11-12

### Added

- Added **Squire** at `environments/squire`: an opt-in, Linux-only realm-tools
  environment without project toolchains or Home Manager activation. Monarch
  and the agent remain separately installed prerequisites. Includes a tool
  and CA-bundle smoke check; existing environments are unchanged.

## [0.4.0] - 2026-11-12

### Added

- Added a `monarch` CLI wrapper and Python 3.14 to the Monarch shell. The wrapper
  runs live source at `/workspace/monarch-alpha`, keeps its uv environment under
  `$XDG_STATE_HOME/monarch-alpha/venv` by default, and disables Python downloads.
- Added Neovim, Node.js (including npm/npx), bat, Herdr, and OpenCode to the
  Monarch default shell. `EDITOR` and `VISUAL` default to `nvim` when unset.
- Added Mermaid CLI, Pandoc, Poppler command-line tools, and QPDF to the Monarch
  default shell, alongside the existing Typst tools. Added ncurses for `clear`.
- Added the Hunk review CLI to both default and Monarch shells, sourced from
  their pinned `llm-agents` inputs.
- Added a revision-pinned `nv` shell and command to the default environment on
  Linux, without replacing `nvim` or changing editor defaults. Documented its
  separate persistent configuration, plugin/parser setup, and update workflow
  in `docs/nv.md`.
- Added realm helper and user-local executable paths to Monarch Home Manager
  sessions: `$MONARCH_REALM_ROOT/.monarch/bin` and `$HOME/.local/bin`.

### Changed

- **Neovim configuration is now realm-owned.** The shared Neovim shell supplies
  the editor and language tools without injecting an `init.lua` or plugin
  configuration. The `homeModules.neovim` name remains as an empty module for
  composition compatibility; users must supply their own editor configuration.
- **Monarch no longer manages global Git configuration through Home Manager.**
  Each realm owns its configuration; Git, Delta, GnuPG, and GitHub CLI remain
  available. The default environment's Git Home Manager selection is unchanged.
- Monarch now selects **OpenCode v2**, available as both `opencode` and
  `opencode2`. The default environment continues to select OpenCode v1.
- Monarch lets `llm-agents` use its own pinned Nixpkgs input to align with
  upstream binary-cache builds instead of forcing it to follow the environment's
  unstable package set. Refreshed environment and coding-agent inputs, including
  the packaged Beads and Dolt dependencies, across the development period.
- **Numtide cache trust is host-managed.** The Monarch flake does not request
  cache settings through `nixConfig`; configure the cache and signing key in
  the Nix daemon before entering the environment. Added provisioning and
  signature-verification guidance in `environments/monarch/README.md`.
- Updated remote flake examples and changelog links to Codeberg, with explicit
  tag, commit, and SSH reference examples.

### Fixed

- `monarch-session-prepare` now selects the platform-appropriate Home Manager
  target: `default` on x86_64 Linux and `${USER}@aarch64` on aarch64 Linux.
  Explicit `MONARCH_HOME_MANAGER_TARGET` overrides still take precedence.
- Resolved Home Manager agent state/cache exports from configured XDG paths
  rather than relying on shell-variable export order. Added a clean-environment
  regression script for generated session variables.
- Configured Linux Python shells for the host's `nix-ld` shim so standalone
  manylinux executables installed by Python package managers can start.
- Limited Bubblewrap to Linux so the shared core module remains evaluation-safe
  on other supported systems.

### Security

- Selected Monarch's Node.js, uv, Python 3.14, and CA certificates from a pinned
  Nixpkgs revision containing the eMudhra compromise fixes. The Monarch CLI
  wrapper uses the selected uv/Python, and Pi uses the selected Node.js runtime
  instead of bundled Bun. Composed and individual Node.js/Python/Pi shells
  replace inherited CA-bundle settings with the selected bundle.
- Added runtime/package checks and the network-dependent `check-monarch-tls`
  app, which checks normal HTTPS and requires clients to reject all 14 published
  compromised eMudhra chains. Re-enter updated environments to use the new
  runtimes and trust stores; existing processes, host/container system trust,
  existing virtual environments, and independently bundled clients are not
  automatically remediated.

### Removed

- Removed the optional nv shell, build check, and source input from Monarch;
  the default environment retains nv.
- Removed repository-tracked Beads state, project-local Git hook configuration,
  and Lefthook from the shared linters shell. Beads remains available through
  Nix shells; validation runs explicitly through scripts and flake checks.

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

[Unreleased]: https://codeberg.org/almostconstant/dev-environments/compare/v0.5.0...main
[0.5.0]: https://codeberg.org/almostconstant/dev-environments/compare/v0.4.0...v0.5.0
[0.4.0]: https://codeberg.org/almostconstant/dev-environments/compare/v0.3.0...v0.4.0
[0.3.0]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.3.0
[0.2.0]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.2.0
[0.1.3]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.3
[0.1.2]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.2
[0.1.1]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.1
[0.1.0]: https://codeberg.org/almostconstant/dev-environments/src/tag/v0.1.0
