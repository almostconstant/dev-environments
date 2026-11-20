# Squire

A small, opt-in environment for Monarch realm operations. It does not replace
`environments/monarch` or change any realm configuration.

## Try it

From this checkout:

```bash
nix develop ./environments/squire
# Or run a command without entering an interactive shell:
nix develop ./environments/squire --command git --version
```

Supported systems: x86_64 Linux and aarch64 Linux.

The baseline supplies Bash, filesystem/archive tools, search, jq, Git, GitHub
CLI, SSH, GnuPG, curl, and CA certificates. It also includes Pi (`pi`), Codex
(`codex`), and OpenCode v2 (`opencode` or `opencode2`). It deliberately omits
compilers, project language runtimes, editors, document tools, and Home Manager
activation.

The baseline uses a lockfile-pinned `nixpkgs-unstable` revision with the eMudhra
CA fixes; the coding agents come from a pinned `llm-agents` input. Pi runs on
Squire's Node.js rather than the bundled Bun runtime. To refresh both inputs
from the repository root:

```bash
nix flake update --flake ./environments/squire nixpkgs llm-agents
nix flake check ./environments/squire
```

**Prerequisites:** Install Nix and Monarch separately. Keep Monarch on the host
PATH and maintain it with the standalone `mup` command. Configure agent
credentials separately; the shell does not log in or change agent defaults.

## Dependency ownership

- Realm: basic operating tools.
- Repository: project setup declared in source control, using its own conventions.
- Province: optional setup for gaps or cross-repository work.
- One-off operation: temporary `nix shell` or `nix run`.

An agent can execute project or province commands in their environment without
restarting itself. Squire adds no automatic discovery, nested interactive-shell
policy, or flake registry override.

The shell replaces `SSL_CERT_FILE` and `NIX_SSL_CERT_FILE` with its selected CA
bundle. Other inherited tools and variables can remain available:
`nix develop` is not isolation. Existing processes keep their old environment.

## Validate

```bash
nix flake check ./environments/squire
```

The smoke check uses only the declared tool paths, runs Git/curl/jq and the
agent version commands, and checks the selected CA bundle. It does not
exercise credentials, remote services, or Monarch.
