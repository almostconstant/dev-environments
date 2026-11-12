# Experimental realm baseline

A small, opt-in environment for realm operations. It does not replace
`environments/monarch` or change any realm configuration.

## Try it

From this checkout:

```bash
nix develop ./environments/realm
# Or run a command without entering an interactive shell:
nix develop ./environments/realm --command git --version
```

Supported systems: x86_64 Linux and aarch64 Linux.

The baseline supplies Bash, filesystem/archive tools, search, jq, Git, GitHub
CLI, SSH, GnuPG, curl, and CA certificates. It deliberately omits compilers,
project language runtimes, editors, document tools, and Home Manager activation.
It uses one pinned Nixpkgs revision with the same CA fixes selected by the
Monarch environment.

**Prerequisites:** Nix, Monarch, and your chosen agent are provisioned
separately. Keep Monarch on the host PATH and maintain it with the standalone
`mup` command. This experiment does not yet package Monarch or an agent;
test it in a fresh terminal, not only inside the full Monarch shell.

## Dependency ownership

- Realm: basic operating tools.
- Repository: project setup declared in source control, using its own conventions.
- Province: optional setup for gaps or cross-repository work.
- One-off operation: temporary `nix shell` or `nix run`.

An agent can execute project or province commands in their environment without
restarting itself. No automatic discovery, nested interactive-shell policy,
flake registry override, or package patch is introduced here.

The shell replaces `SSL_CERT_FILE` and `NIX_SSL_CERT_FILE` with its selected CA
bundle. Other inherited tools and variables can remain available:
`nix develop` is not isolation. Existing processes keep their old environment.

## Validate

```bash
nix flake check ./environments/realm
```

The smoke check uses only the declared tool paths, resolves the baseline
commands, runs Git/curl/jq, and checks the selected CA bundle. It does not
exercise credentials, remote services, Monarch, or agent startup.
