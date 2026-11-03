_:
let
  defaultProfile = [
    "core"
    "bash"
    "tmux"
    "prompt"
    "node"
    "python"
    "mermaid"
    "pandoc"
    "typst"
    "poppler"
    "qpdf"
    "neovim"
    "codex"
    "opencode2"
    "pi"
    "herdr"
    "dolt"
    "beads"
    "git"
    "gh"
    "hunk"
  ];
in
{
  perSystem =
    {
      self',
      pkgs,
      monarchSecurity,
      ...
    }:
    let
      monarchProjectRoot = "/workspace/monarch-alpha";
      monarchCli = pkgs.writeShellScriptBin "monarch" ''
        set -euo pipefail

        project_root="${monarchProjectRoot}"

        if [ ! -d "$project_root" ]; then
          echo "monarch: project root not found: $project_root" >&2
          exit 1
        fi

        if [ -n "''${HOME:-}" ]; then
          : "''${XDG_STATE_HOME:=$HOME/.local/state}"
        fi

        if [ -z "''${XDG_STATE_HOME:-}" ]; then
          echo "monarch: XDG_STATE_HOME is unset and HOME is unavailable" >&2
          exit 1
        fi

        export XDG_STATE_HOME
        export UV_PROJECT_ENVIRONMENT="''${UV_PROJECT_ENVIRONMENT:-$XDG_STATE_HOME/monarch-alpha/venv}"
        export UV_LINK_MODE="''${UV_LINK_MODE:-copy}"
        export UV_PYTHON_DOWNLOADS=never

        exec ${monarchSecurity.uv}/bin/uv --project "$project_root" run --no-dev --python ${monarchSecurity.python314}/bin/python3.14 monarch "$@"
      '';
      missingShells = builtins.filter (name: !(builtins.hasAttr name self'.devShells)) defaultProfile;
    in
    {
      devShells.default =
        if missingShells == [ ] then
          pkgs.mkShell {
            inputsFrom = builtins.map (name: self'.devShells.${name}) defaultProfile;

            packages =
              with pkgs;
              [
                bashInteractive
                ncurses
                coreutils
                findutils
                gnugrep
                gnused
                gnutar
                gzip
                procps
                util-linux
                openssh
                gnupg
                bat
                monarchCli
              ]
              ++ [
                monarchSecurity.cacert
                monarchSecurity.python314
                monarchSecurity.uv
              ];

            shellHook = ''
              hm_user="''${USER:-}"
              if [ -z "$hm_user" ] && command -v id >/dev/null 2>&1; then
                hm_user="$(id -un 2>/dev/null || true)"
              fi

              for hm_session_vars in \
                "''${HOME:-}/.nix-profile/etc/profile.d/hm-session-vars.sh" \
                "''${HOME:-}/.local/state/nix/profile/etc/profile.d/hm-session-vars.sh" \
                "''${HOME:-}/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh" \
                "/etc/profiles/per-user/$hm_user/etc/profile.d/hm-session-vars.sh"
              do
                if [ -f "$hm_session_vars" ]; then
                  # shellcheck disable=SC1090
                  . "$hm_session_vars"
                  break
                fi
              done

              export SSL_CERT_FILE=${monarchSecurity.cacert}/etc/ssl/certs/ca-bundle.crt
              export NIX_SSL_CERT_FILE="$SSL_CERT_FILE"

              if [ -n "''${HOME:-}" ]; then
                : "''${XDG_CONFIG_HOME:=$HOME/.config}"
                : "''${XDG_DATA_HOME:=$HOME/.local/share}"
                : "''${XDG_CACHE_HOME:=$HOME/.cache}"
                : "''${XDG_STATE_HOME:=$HOME/.local/state}"
              fi

              if [ -n "''${XDG_STATE_HOME:-}" ]; then
                : "''${PI_CODING_AGENT_DIR:=$XDG_STATE_HOME/pi/agent}"
                : "''${CODEX_HOME:=$XDG_STATE_HOME/codex}"
                : "''${GH_CONFIG_DIR:=$XDG_STATE_HOME/gh}"
                : "''${CLAUDE_CONFIG_DIR:=$XDG_STATE_HOME/claude}"
              fi

              : "''${EDITOR:=nvim}"
              : "''${VISUAL:=$EDITOR}"

              export XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME
              export PI_CODING_AGENT_DIR CODEX_HOME GH_CONFIG_DIR CLAUDE_CONFIG_DIR
              export EDITOR VISUAL

              for state_dir in \
                "''${XDG_CONFIG_HOME:-}" \
                "''${XDG_DATA_HOME:-}" \
                "''${XDG_CACHE_HOME:-}" \
                "''${XDG_STATE_HOME:-}" \
                "''${PI_CODING_AGENT_DIR:-}" \
                "''${CODEX_HOME:-}" \
                "''${GH_CONFIG_DIR:-}" \
                "''${CLAUDE_CONFIG_DIR:-}"
              do
                if [ -n "$state_dir" ] && [ ! -d "$state_dir" ]; then
                  mkdir -p "$state_dir" >/dev/null 2>&1 || true
                fi
              done
            '';
          }
        else
          throw "monarch defaultProfile references missing devShells: ${builtins.concatStringsSep ", " missingShells}";

      checks.monarch-cli-wrapper = pkgs.runCommand "monarch-cli-wrapper" { } ''
        script="${monarchCli}/bin/monarch"

        ${pkgs.gnugrep}/bin/grep -F '${monarchProjectRoot}' "$script" >/dev/null
        ${pkgs.gnugrep}/bin/grep -F 'UV_PROJECT_ENVIRONMENT' "$script" >/dev/null
        ${pkgs.gnugrep}/bin/grep -F 'UV_PYTHON_DOWNLOADS=never' "$script" >/dev/null
        ${pkgs.coreutils}/bin/test -x "${monarchSecurity.python314}/bin/python3.14"

        touch "$out"
      '';
    };
}
