_:
{
  perSystem =
    { pkgs, system, ... }:
    let
      version = "0.9.5";
      sources = {
        x86_64-linux = {
          package = "hunkdiff-linux-x64";
          hash = "sha512-g92wz2I3TOMAMAzEtythiprTeGo+RU+OvLir5359hXLJpNVfQOw6YbXXEvmSfhJgzBxMn5ZxcmXf5esnLkxcfQ==";
        };
        aarch64-linux = {
          package = "hunkdiff-linux-arm64";
          hash = "sha512-FQkGV7cT6a6qeREnwk7rU9CIKfv86NWL0ZJGvpzvHmcpOvgH8TcNIhgmntroaxTVWnxBvpTCaOKNMyZ/8P7iow==";
        };
        x86_64-darwin = {
          package = "hunkdiff-darwin-x64";
          hash = "sha512-s45rICBwFq/V68/jJz0rjkwMwKxyOV2tLg4XE7IzVk+czyGhl9gZSW7oae8pj1Ei1GFKJFVUvqw3w/pqqjka3w==";
        };
        aarch64-darwin = {
          package = "hunkdiff-darwin-arm64";
          hash = "sha512-rddb6hy075BoQmbQSu7fnFCIiBiyIE55SfKdKefizyVKphrGAdcRX8uL/teAkXH6fnNvUwEDCMUsByNU4RrSWQ==";
        };
      };
      source = sources.${system} or (throw "hunk is not packaged for ${system}");
      hunk = pkgs.stdenvNoCC.mkDerivation {
        pname = "hunk";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://registry.npmjs.org/${source.package}/-/${source.package}-${version}.tgz";
          inherit (source) hash;
        };

        nativeBuildInputs = pkgs.lib.optionals pkgs.stdenvNoCC.hostPlatform.isLinux [
          pkgs.patchelf
        ];

        installPhase = ''
          runHook preInstall

          install -Dm755 bin/hunk "$out/bin/hunk"
          install -Dm644 LICENSE "$out/share/doc/hunk/LICENSE"
        ''
        + pkgs.lib.optionalString pkgs.stdenvNoCC.hostPlatform.isLinux ''

          patchelf --set-interpreter "${pkgs.stdenv.cc.bintools.dynamicLinker}" "$out/bin/hunk"
        ''
        + ''

          runHook postInstall
        '';

        meta = {
          description = "Review-first terminal diff viewer for agent-authored changesets";
          homepage = "https://github.com/modem-dev/hunk";
          license = pkgs.lib.licenses.mit;
          mainProgram = "hunk";
          platforms = builtins.attrNames sources;
        };
      };
    in
    {
      devShells.hunk = pkgs.mkShell {
        packages = [ hunk ];
      };
    };
}
