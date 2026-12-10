# nv in persistent containers

Supported Linux default shells provide `nv` alongside minimal
`nvim`. The Monarch default shell excludes `nv` and its bundled tooling.
`nv` is explicit: `EDITOR` and `VISUAL` still default to `nvim`.

The environment pins nv revision
`d95bd4d34ce28dd78cbdaf2b28f163df52c9d3de` in the default environment flake and
uses that revision's `nv.nix`, injecting the environment's pinned
`nixpkgs-unstable`. The package contract rejects any injected Neovim outside
its supported 0.12 series and supplies Neovim plus external tools; it does not
include the Lua configuration. Update nv and `nixpkgs-unstable` together when
that compatibility assertion changes.

## Persistent checkout and config

Use `$HOME/.local/src/nv` as the persistent writable checkout, or mount another
persistent path and set `NV_CHECKOUT` to it. Keep the checkout and these paths
across container recreation:

- `${XDG_CONFIG_HOME:-$HOME/.config}/nv` — symlink to the checkout
- `${XDG_DATA_HOME:-$HOME/.local/share}/nv` — plugins and Tree-sitter parsers
- `${XDG_STATE_HOME:-$HOME/.local/state}/nv` — editor state

Persisting `${XDG_CACHE_HOME:-$HOME/.cache}/nv` avoids rebuilding disposable
cache but is optional. Create the checkout and symlink manually:

```bash
NV_REV=d95bd4d34ce28dd78cbdaf2b28f163df52c9d3de
NV_CHECKOUT=${NV_CHECKOUT:-$HOME/.local/src/nv}
config=${XDG_CONFIG_HOME:-$HOME/.config}/nv

git clone https://github.com/almostconstant/nv.git "$NV_CHECKOUT"
git -C "$NV_CHECKOUT" checkout "$NV_REV"

if [ -e "$config" ] || [ -L "$config" ]; then
  if [ ! -L "$config" ] || [ "$(readlink -f "$config")" != "$(readlink -f "$NV_CHECKOUT")" ]; then
    printf 'Refusing existing config path: %s\n' "$config" >&2
    exit 1
  fi
else
  mkdir -p "$(dirname "$config")"
  ln -s "$NV_CHECKOUT" "$config"
fi
```

Do not run nv's `scripts/install.sh` in these environments. It installs a second
profile package; environment composition already supplies `nv`.

## Initialize plugins and parsers

Initial setup needs network access. Initialize plugins first, then install and
update nv's declared parsers:

```bash
nv --headless -i NONE +qa
nv --headless -i NONE \
  '+lua local ts = require("nvim-treesitter"); local parsers = require("nv.treesitter").parsers; ts.install(parsers):wait(300000); ts.update(parsers):wait(300000)' \
  +qa
```

These commands write below `${XDG_DATA_HOME:-$HOME/.local/share}/nv`. This
workflow does not promise cold-offline bootstrap or configured macOS runtime
support.

## Update nv

Package and configuration revisions must remain compatible:

1. Choose and inspect one nv revision, including its `nv.nix` changes.
2. Change the `nv.url` revision in `environments/default/flake.nix`.
3. Run `nix flake update nv --flake ./environments/default` from the repository root.
4. Fetch and check out the same revision in the persistent checkout.
5. Run the default environment flake checks, then rerun plugin/parser initialization
   and a configured `nv --headless +qa` startup before using the new revision.

Commit the lock file with the source-pin change. Never overwrite local checkout
changes; commit, stash, or discard them explicitly before switching revisions.
