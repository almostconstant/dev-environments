{ inputs, ... }:
{
  perSystem =
    {
      pkgs,
      self',
      system,
      ...
    }:
    let
      inherit (inputs.llm-agents.packages.${system}) codex opencode2;
      # Use Node from the same Nixpkgs revision as the CA bundle.
      pi = inputs.llm-agents.packages.${system}.pi.override {
        useBun = false;
        buildNpmPackage = pkgs.buildNpmPackage.override { nodejs = pkgs.nodejs_22; };
      };
      opencode = pkgs.writeShellScriptBin "opencode" ''
        exec ${opencode2}/bin/opencode2 "$@"
      '';
      tools = with pkgs; [
        bashInteractive
        coreutils
        findutils
        gnugrep
        gnused
        gnutar
        gzip
        unzip
        less
        ripgrep
        jq
        git
        gh
        openssh
        gnupg
        curl
        cacert
        pi
        codex
        opencode2
        opencode
      ];
      trust = ''
        export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
        export NIX_SSL_CERT_FILE="$SSL_CERT_FILE"
      '';
    in
    {
      devShells.default = pkgs.mkShellNoCC {
        packages = tools;
        shellHook = trust;
      };

      checks.realm-tools = pkgs.runCommand "realm-tools" { } ''
        export PATH=${pkgs.lib.makeBinPath tools}
        export HOME="$TMPDIR"
        export SSL_CERT_FILE=/stale/ca-bundle.crt
        export NIX_SSL_CERT_FILE=/stale/nix-ca-bundle.crt
        . ${pkgs.writeText "realm-shell-hook" self'.devShells.default.shellHook}

        for command in bash env find grep sed tar gzip unzip less rg jq git gh ssh gpg curl; do
          command -v "$command" >/dev/null
        done

        git --version
        curl --version
        pi --version
        codex --version
        opencode2 --version
        opencode --version
        printf '{"realm":true}' | jq -e '.realm == true'
        test -s "$SSL_CERT_FILE"
        test "$SSL_CERT_FILE" = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
        test "$SSL_CERT_FILE" = "$NIX_SSL_CERT_FILE"
        touch "$out"
      '';
    };
}
