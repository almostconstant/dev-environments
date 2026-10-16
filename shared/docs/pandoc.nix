_: {
  perSystem =
    { pkgs, ... }:
    {
      devShells.pandoc = pkgs.mkShell {
        packages = [ pkgs.pandoc ];
      };
    };
}
