_: {
  perSystem =
    { pkgs, ... }:
    {
      devShells.qpdf = pkgs.mkShell {
        packages = [ pkgs.qpdf ];
      };
    };
}
