# Monarch Alpha environment

Nix flake entrypoint for isolated Monarch Alpha agent workspaces.

## Flake reference

From this repository checkout:

```bash
MONARCH_DEVENV_FLAKE=./environments/monarch
```

From Codeberg, pin to an immutable tag or commit for reproducibility:

```bash
MONARCH_DEVENV_FLAKE="git+https://codeberg.org/almostconstant/dev-environments.git?ref=v0.3.0&dir=environments/monarch"
MONARCH_DEVENV_FLAKE="git+https://codeberg.org/almostconstant/dev-environments.git?rev=<commit>&dir=environments/monarch"
```

For moving-tip testing on the default branch:

```bash
MONARCH_DEVENV_FLAKE="git+https://codeberg.org/almostconstant/dev-environments.git?dir=environments/monarch"
```

Write-capable users can use the SSH form:

```bash
MONARCH_DEVENV_FLAKE="git+ssh://git@codeberg.org/almostconstant/dev-environments.git?dir=environments/monarch"
```

## Contract

```bash
nix develop "$MONARCH_DEVENV_FLAKE"
nix run "$MONARCH_DEVENV_FLAKE#monarch-session-prepare"
nix flake check "$MONARCH_DEVENV_FLAKE"
```

The default shell provides the required Monarch user-space tools and sets
non-overriding XDG/editor defaults. It includes Python 3.14, Neovim, and a
`monarch` wrapper that runs the live mounted source at `/workspace/monarch-alpha`
without using the bind-mounted project `.venv` or uv-managed Python downloads.

Agent state resolves under `$XDG_STATE_HOME`:

- `PI_CODING_AGENT_DIR=$XDG_STATE_HOME/pi/agent`
- `CODEX_HOME=$XDG_STATE_HOME/codex`
- `GH_CONFIG_DIR=$XDG_STATE_HOME/gh`
- `CLAUDE_CONFIG_DIR=$XDG_STATE_HOME/claude`
- `EDITOR=nvim`
- `VISUAL=nvim`

## Numtide binary cache

The pinned `llm-agents` input selects the coding-agent packages. Numtide's
binary cache can supply matching prebuilt outputs instead of local builds;
it does not select or update package versions.

Configure cache trust when provisioning the host or container, before entering
the environment. This flake does not declare cache settings in `nixConfig`, and
entering it alone does not enable Numtide on a fresh host.

For native multi-user Nix, an administrator should add these settings to
`/etc/nix/nix.conf` (or a file it includes), then restart `nix-daemon` so it
loads the updated configuration:

```ini
extra-substituters = https://cache.numtide.com
extra-trusted-public-keys = niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
```

The `extra-` settings retain the default NixOS cache and signing key. Keep
`require-sigs = true`; do not disable signature verification or add ordinary
users to `trusted-users` to make substitutions work. These system-level
settings let ordinary daemon clients use the cache without accepting
flake-supplied configuration; `accept-flake-config` can remain `false`.

The `monarch-docker-nix` image installs the same cache URL and public key in
image-owned `/etc/nix/nix.conf`, outside the persisted `/nix` volume. This keeps
retained store volumes from hiding updated image configuration. Native hosts
need their own provisioning; the development flake does not perform it.

Check the effective configuration as the normal development user:

```bash
nix config show | grep -E '^(substituters|trusted-public-keys|require-sigs|trusted-users|accept-flake-config) ='
```

Expect Numtide alongside `cache.nixos.org`, its signing key in
`trusted-public-keys`, and `require-sigs = true`. No broad user trust or
flake-config acceptance is needed. This checks configuration, not whether a
specific output is cached. To check an exact output and its signature:

```bash
nix path-info --store https://cache.numtide.com /nix/store/<exact-output>
nix store verify --store https://cache.numtide.com --no-contents /nix/store/<exact-output>
```

Cache coverage is not guaranteed. Missing outputs must be built locally (or by
a configured remote builder); local overrides, such as Monarch's patched Pi
runtime, may produce outputs that differ from upstream cached packages.

## OpenCode

The Monarch shell selects OpenCode v2 from the pinned `llm-agents` input.
Run it with `opencode` or `opencode2`; both commands launch the same v2 binary.
Re-enter the environment after updating the checkout to use the new package.

## TLS trust and runtime checks

Monarch selects Node.js, uv, Python 3.14, and CA certificates from the same
lockfile-pinned `nixpkgs-unstable` input as Neovim. Refresh that input to pick up
runtime and trust-store fixes, then run the checks below.
Pi uses its upstream Node entry point on the selected Node.js runtime instead
of the bundled Bun executable. Python uses the selected external CA bundle;
its version alone does not determine whether its trust store is safe.

The composed shell and the Node.js, Python, and Pi shells replace inherited
`SSL_CERT_FILE` and `NIX_SSL_CERT_FILE` values with the selected CA bundle.
Re-enter the environment after updating the checkout; existing processes keep
their old executables and trust stores.

Run the network-dependent regression check without activating Home Manager:

```bash
nix run ./environments/monarch#check-monarch-tls
```

This checks normal HTTPS and requires curl, Node, Pi's actual Node runtime,
Python, and uv to reject all 14 published compromised eMudhra chains with
certificate errors. DNS failures and timeouts fail the check, rather than
counting as successful rejection. The uv check reads public package metadata;
it does not install packages.

This does not remediate Docker's system profile, existing virtual environments,
third-party CA bundles such as certifi, or other standalone coding agents.

## Session preparation controls

`monarch-session-prepare` builds and runs a platform-appropriate Home Manager
activation package for the current `USER`/`HOME` with `--impure`: `default` on
`x86_64-linux`, and `${USER}@aarch64` on `aarch64-linux`. It is safe to rerun.

Controls:

- `MONARCH_SKIP_HOME_MANAGER=1` disables activation.
- `MONARCH_HOME_MANAGER_TARGET=<target>` overrides the platform default Home Manager target.
- `MONARCH_HOME_MANAGER_FLAKE=<flake-ref>` overrides the flake source.
- `MONARCH_HOME_MANAGER_REFRESH=1` adds `--refresh` while building activation.
- `MONARCH_HOME_MANAGER_BACKUP_EXT=<ext>` controls Home Manager backup extension (`monarch-backup`).
- `MONARCH_HOME_MANAGER_BACKUP_EXT=none` disables backups.

The beads executable is `bd`.
