{ lib, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.python = pkgs.mkShell {
        packages = with pkgs; [
          python3
          uv
        ];

        shellHook = lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
          export NIX_LD=${pkgs.stdenv.cc.bintools.dynamicLinker}
          export NIX_LD_LIBRARY_PATH=${lib.makeLibraryPath [ pkgs.stdenv.cc.cc ]}
        '';
      };
    };
}
