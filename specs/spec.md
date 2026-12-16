# Dev Environments Specification

## Purpose

This repository defines reusable Nix modules and environment-specific flake entrypoints.

- `shared/` is the reusable module library.
- `environments/<name>/` owns each environment's flake entrypoint and composition.

The repo focuses on toolchains and user-space developer configuration. Container/runtime orchestration is out of scope.

## Architecture

### 1) Shared Module Layer

`shared/` contains composable flake-parts modules grouped by feature:

- `shared/core.nix`
- `shared/languages/*.nix`
- `shared/editors/*.nix`
- `shared/shell/*.nix`
- `shared/git/*.nix`
- `shared/ai/*.nix`
- `shared/docs/*.nix`
- `shared/data/*.nix`
- `shared/quality/*.nix`
- `shared/utils/*.nix`

Each module may expose:

- `perSystem.devShells.<name>`
- optional `flake.homeModules.<name>`

Modules must remain evaluation-safe across supported systems.

The core shell must expose Bubblewrap and `iputils` only on Linux.

### 2) Environment Entrypoint Layer

Each environment is a self-contained subflake in `environments/<name>/`.

Current environments:

- `environments/default/flake.nix`
- `environments/default/default.nix`
- `environments/default/bash.nix`
- `environments/default/home-modules.nix`
- `environments/default/home.nix`
- `environments/default/flake.lock`
- `environments/monarch/flake.nix`
- `environments/monarch/default.nix`
- `environments/monarch/bash.nix`
- `environments/monarch/home-modules.nix`
- `environments/monarch/home.nix`
- `environments/monarch/flake.lock`

`environments/default/flake.nix` imports `shared/` via `import-tree` and composes outputs for that environment.

### 3) Composition Source of Truth

Composition membership is defined directly in each environment entrypoint.

- `environments/default/default.nix` defines the module list used to build `devShells.default`.
- Additional environments should define their own composition locally unless intentional sharing is introduced.

`environments/default/default.nix` must validate composition references before building the composed shell. Missing `devShells.<name>` references are treated as configuration errors and fail with a clear message.

## Squire — Experimental Realm Baseline

Squire (`environments/squire/`) is an opt-in, Linux-only experiment. It must not change
existing default or Monarch environments or activate Home Manager.

It provides basic shell, filesystem, search, JSON, Git/GitHub, SSH, signing, and
HTTPS tools through `devShells.default`. It must use `mkShellNoCC`, one
lockfile-pinned package set from `nixpkgs-unstable` containing the eMudhra
trust-store fixes, and an explicit local package list. Its shell must select
that package set's CA bundle even when inherited certificate variables point
elsewhere.

Squire must provide Pi, Codex, and OpenCode v2 from a lockfile-pinned
`llm-agents` input. OpenCode v2 must be available as both `opencode` and
`opencode2`. Pi must use its Node entry point and a Node runtime from Squire's
Nixpkgs package set so it gets the eMudhra trust-store fixes. Monarch remains
a separately provisioned prerequisite. The shell must not run a Monarch
source checkout or install tools at shell entry. Project toolchains, editors,
document tools, automatic scope activation, and registry overrides are out of
scope. Repository-owned setup remains authoritative; optional province setup
covers integration gaps.

A smoke check must run the baseline commands and harness version commands with
only the declared tool paths, and verify the selected certificate bundle.

## Home Manager Model

Home Manager is assembled per environment (not globally at repo root).

- Module registry is declared in `environments/default/home-modules.nix`.
- Target home configurations are declared in `environments/default/home.nix`.

Home targets are parameterized as a list of `{ name, system, username, homeDirectory }` records.

In `environments/default/home.nix`, `username` and `homeDirectory` are derived from `USER` and `HOME` (no repository-bound hardcoded user paths).

For the default environment, baseline Bash behavior is declared in `shared/shell/bash.nix` for broad reuse, while default-specific Bash behavior is declared in `environments/default/bash.nix`.

The Monarch environment must not select `flake.homeModules.git`; each Realm
owns its global Git configuration outside Home Manager. Its composed shell must
still provide Git, Delta, GnuPG, and GitHub CLI.

Editor modules that expose both a dev shell and Home Manager configuration must
keep their shell runtime aligned with the Home Manager configuration. In
particular, `devShells.neovim` must provide the Neovim plugins required by the
Home Manager `init.lua`, because composed shells may put the dev-shell `nvim`
before Home Manager's profile wrapper in `PATH`.

Default Bash runtime injection contract:

- `DEVENV_CONFIG_ROOT`: optional directory used to derive default source paths (default `${XDG_CONFIG_HOME:-$HOME/.config}/dev-environments`)
- `DEVENV_BASH_SOURCES`: optional colon-separated file list to source in order

When `DEVENV_BASH_SOURCES` is unset, the default source list is:

- `$DEVENV_CONFIG_ROOT/default.local.sh`
- `$DEVENV_CONFIG_ROOT/default.secrets.sh`

## Usage Contract

Local usage:

```bash
nix develop ./environments/default
nix develop ./environments/default#go
nix flake check ./environments/default
```

Remote usage:

```bash
nix develop "git+https://codeberg.org/almostconstant/dev-environments.git?dir=environments/default"
nix develop "git+https://codeberg.org/almostconstant/dev-environments.git?ref=v0.3.0&dir=environments/default"
nix develop "git+https://codeberg.org/almostconstant/dev-environments.git?rev=<commit>&dir=environments/default"
```

Monarch Alpha usage:

```bash
MONARCH_DEVENV_FLAKE="git+https://codeberg.org/almostconstant/dev-environments.git?dir=environments/monarch"
MONARCH_DEVENV_FLAKE="git+https://codeberg.org/almostconstant/dev-environments.git?ref=v0.3.0&dir=environments/monarch"
MONARCH_DEVENV_FLAKE="git+https://codeberg.org/almostconstant/dev-environments.git?rev=<commit>&dir=environments/monarch"
MONARCH_DEVENV_FLAKE="git+ssh://git@codeberg.org/almostconstant/dev-environments.git?dir=environments/monarch"
nix develop "$MONARCH_DEVENV_FLAKE"
nix run "$MONARCH_DEVENV_FLAKE#monarch-session-prepare"
nix flake check "$MONARCH_DEVENV_FLAKE"
```

The Monarch flake must not request binary cache settings through `nixConfig`.
Operators must configure optional binary caches and their trusted public keys
in the Nix daemon configuration.

`monarch-session-prepare` must choose a platform-appropriate Home Manager target
by default: `homeConfigurations.default` on `x86_64-linux`, and
`homeConfigurations.${USER}@aarch64` on `aarch64-linux`. An explicit
`MONARCH_HOME_MANAGER_TARGET` always overrides this default.

The Monarch environment must include Neovim in its default shell and Home
Manager module selection, with `EDITOR`/`VISUAL` defaulting to `nvim` when not
otherwise set.

The Monarch environment must include Node.js in its default shell, including
the `npm` and `npx` commands provided by Node.js.

The Monarch Node.js, uv, Python 3.14, and CA bundle must come from the
lockfile-pinned `nixpkgs-unstable` input and retain the eMudhra compromise fixes.
Both the composed shell and the individual Node.js, Python, and Pi shells
must use these packages.
The Monarch CLI wrapper must use the same patched uv and Python. Pi must use
its upstream Node entry point with the patched Node.js runtime rather than
an affected bundled Bun runtime. Monarch shells must select the patched CA
bundle for system-trust clients, including when inherited container variables
point to an older bundle. Docker's system trust store and other independently
bundled clients remain outside this guarantee.

The Monarch environment must include Herdr and OpenCode v2 in its default shell.
OpenCode v2 must be available as both `opencode` and `opencode2` from the pinned
`llm-agents` input. The default environment continues to select OpenCode v1.

The default and Monarch environments must include the Hunk review CLI from
their pinned `llm-agents` input in their default shells.

On supported Linux systems, the default environment must expose
`nv` as an additive, explicitly invoked editor from a revision-pinned nv source
using nv's `nv.nix` package contract. This must not replace the existing
`nvim` package or change `EDITOR`/`VISUAL`. Runtime configuration remains a
persistent writable nv checkout linked manually at
`${XDG_CONFIG_HOME:-$HOME/.config}/nv`; environment activation must not run nv's
host profile installer or overwrite an existing config path. Plugin and parser
bootstrap, persistent XDG data/state, and package/config compatibility updates
remain explicit operator actions. macOS runtime support, immutable config
packaging, cold-offline bootstrap, and nv repository changes are out of scope.

The Monarch environment must exclude `nv` and its bundled tooling, including
its optional shell, build check, and source input.

The Monarch environment must not expose Claude Code or GitHub Copilot CLI
shells or configure their state.

The Monarch environment must include `bat` and `fd` in its default shell.

The Monarch environment must provide the `clear` command from `pkgs.ncurses` in its default shell.

The Monarch environment must include Mermaid CLI, Pandoc, Typst, Poppler command-line tools, and QPDF in its default shell.

The Monarch environment must keep persistent tool state below XDG locations and
provide non-overriding defaults for `PI_CODING_AGENT_DIR`, `CODEX_HOME`, and
`GH_CONFIG_DIR` below `$XDG_STATE_HOME`.

The Monarch environment must include `$MONARCH_REALM_ROOT/.monarch/bin` and
`$HOME/.local/bin` on `PATH` so realm-local helpers, user-local tools, and
container-installed shortcuts remain available in interactive and Nix
development shells.

On Linux, the Python development shell must configure `NIX_LD` and
`NIX_LD_LIBRARY_PATH` so standalone manylinux executables installed by Python
package managers can use the realm runtime's `nix-ld` compatibility shim.

The Monarch environment must provide Python 3.14 and a `monarch` command on
`PATH`. The `monarch` command must run the live mounted Monarch Alpha source at
`/workspace/monarch-alpha`, store its uv project environment outside the
bind-mounted project checkout by default, and disable uv-managed Python
downloads. Its default uv project environment is:

```text
$XDG_STATE_HOME/monarch-alpha/venv
```

## Repository Workflow Contract

This repository must not require project-local Git hooks to commit, merge, or push.
Validation is run explicitly through `scripts/` and Nix flake checks.

This repository must not track project-local Beads state such as `.beads/`.
The Beads CLI may still be exposed by Nix shells as an optional tool dependency.

## Design Rules

1. Reusable modules belong in `shared/`.
2. Environment-specific wiring belongs in `environments/<name>/`.
3. Keep only one active source of truth for a given composition.
4. Do not store plaintext secrets in git or in Nix expressions that land in the Nix store.
5. Prefer strict types over raw types for module options where possible.

## Non-Goals

- Docker image/runtime orchestration
- NixOS system-level configuration
- Project-specific dependency management
