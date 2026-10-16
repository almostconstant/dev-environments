_: {
  perSystem =
    { pkgs, ... }:
    {
      devShells.poppler = pkgs.mkShell {
        packages = [ pkgs.poppler-utils ];
      };
    };
}
