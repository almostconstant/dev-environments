{ inputs, lib, ... }:
{
  perSystem =
    {
      pkgs,
      pkgsUnstable,
      system,
      self',
      ...
    }:
    let
      node = pkgsUnstable.nodejs_22;
      ca = pkgsUnstable.cacert;
      pi = inputs.llm-agents.packages.${system}.pi.override {
        useBun = false;
        buildNpmPackage = pkgsUnstable.buildNpmPackage.override { nodejs = node; };
      };
      trust = ''
        export SSL_CERT_FILE=${ca}/etc/ssl/certs/ca-bundle.crt
        export NIX_SSL_CERT_FILE="$SSL_CERT_FILE"
      '';
    in
    {
      devShells.node = lib.mkForce (
        pkgs.mkShell {
          packages = [
            node
            ca
          ];
          shellHook = trust;
        }
      );
      devShells.python = lib.mkForce (
        pkgs.mkShell {
          packages = [
            pkgsUnstable.python314
            pkgsUnstable.uv
            ca
          ];
          shellHook = trust + ''
            export NIX_LD=${pkgs.stdenv.cc.bintools.dynamicLinker}
            export NIX_LD_LIBRARY_PATH=${lib.makeLibraryPath [ pkgs.stdenv.cc.cc ]}
          '';
        }
      );
      devShells.pi = lib.mkForce (
        pkgs.mkShell {
          packages = [
            pi
            ca
          ];
          shellHook = trust + ''
            if [ -n "''${HOME:-}" ]; then
              : "''${XDG_STATE_HOME:=$HOME/.local/state}"
            fi
            : "''${PI_CODING_AGENT_DIR:=$XDG_STATE_HOME/pi/agent}"
            export XDG_STATE_HOME PI_CODING_AGENT_DIR
            if [ -n "$PI_CODING_AGENT_DIR" ] && [ ! -d "$PI_CODING_AGENT_DIR" ]; then
              mkdir -p "$PI_CODING_AGENT_DIR" >/dev/null 2>&1 || true
            fi
          '';
        }
      );

      checks.monarch-tls-runtimes =
        assert lib.versionAtLeast node.version "22.23.4";
        assert lib.versionAtLeast pkgsUnstable.uv.version "0.13.4";
        assert lib.versionAtLeast ca.version "3.131.1";
        assert builtins.elem node self'.devShells.default.nativeBuildInputs;
        assert builtins.elem pkgsUnstable.uv self'.devShells.default.nativeBuildInputs;
        assert builtins.elem pkgsUnstable.python314 self'.devShells.default.nativeBuildInputs;
        assert builtins.elem pi self'.devShells.default.nativeBuildInputs;
        pkgs.runCommand "monarch-tls-runtimes" { } ''
          ${pkgs.gnugrep}/bin/grep -F '${node}/bin/node' '${pi}/bin/.pi-wrapped'
          hook=${pkgs.writeText "monarch-shell-hook" self'.devShells.default.shellHook}
          ${pkgs.bash}/bin/bash -n "$hook"
          ${pkgs.gnugrep}/bin/grep -F 'export SSL_CERT_FILE=${ca}/etc/ssl/certs/ca-bundle.crt' "$hook"
          ${pi}/bin/pi --version
          touch "$out"
        '';

      apps.check-monarch-tls = {
        type = "app";
        meta.description = "Check Monarch clients against all 14 compromised eMudhra chains";
        program = lib.getExe self'.packages.check-monarch-tls;
      };

      packages.check-monarch-tls = pkgs.writeShellApplication {
        name = "check-monarch-tls";
        runtimeInputs = [
          self'.packages.monarch-tls-tools
          pkgs.curl
        ];
        text = trust + builtins.readFile ../../scripts/check-monarch-tls.sh;
      };

      packages.monarch-tls-tools = pkgs.symlinkJoin {
        name = "monarch-tls-tools";
        paths = [
          node
          pkgsUnstable.python314
          pkgsUnstable.uv
          pi
          ca
        ];
      };
    };
}
