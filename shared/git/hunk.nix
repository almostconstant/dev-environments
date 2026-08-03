_:
{
  perSystem =
    { pkgs, system, ... }:
    let
      version = "0.17.7";
      sources = {
        x86_64-linux = {
          package = "hunkdiff-linux-x64";
          hash = "sha512-GzahwEN11INrihfvnzm5SYKTE1AP1/WtXlCAUTILxclsWgGD9fc4jSKztQLyHCpBnL2gDvadDHppseiRoL3PAQ==";
        };
        aarch64-linux = {
          package = "hunkdiff-linux-arm64";
          hash = "sha512-KGYMKcpokoXclzDszj7BvPM6sUFmcmeqz9jvR2pZOy7jjLcm0FSSSRbK+yv8tegxrm3vM0dMcClZp1A/mt1MAQ==";
        };
        x86_64-darwin = {
          package = "hunkdiff-darwin-x64";
          hash = "sha512-0INwOjd/9GVSuLeLSVIEbuf9NpguUfLmC3JEj9mU6o3o4OcZldnln7xTehZldYI3dLiqU1bpuaTuY4+2KpLlWw==";
        };
        aarch64-darwin = {
          package = "hunkdiff-darwin-arm64";
          hash = "sha512-uKmYRZa7koBlZvrnzvkBpPq7to05pHq9tUNaztwwPj2pJtvHNBVL7HSshu5ZG4MqIJYdW40LWPeowK0AHcAing==";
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
