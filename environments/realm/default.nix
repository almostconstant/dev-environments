_: {
  perSystem =
    { pkgs, self', ... }:
    let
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
        export SSL_CERT_FILE=/stale/ca-bundle.crt
        export NIX_SSL_CERT_FILE=/stale/nix-ca-bundle.crt
        . ${pkgs.writeText "realm-shell-hook" self'.devShells.default.shellHook}

        for command in bash env find grep sed tar gzip unzip less rg jq git gh ssh gpg curl; do
          command -v "$command" >/dev/null
        done

        git --version
        curl --version
        printf '{"realm":true}' | jq -e '.realm == true'
        test -s "$SSL_CERT_FILE"
        test "$SSL_CERT_FILE" = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
        test "$SSL_CERT_FILE" = "$NIX_SSL_CERT_FILE"
        touch "$out"
      '';
    };
}
