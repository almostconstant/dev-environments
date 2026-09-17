{ inputs, ... }:
{
  perSystem =
    {
      pkgs,
      pkgsUnstable,
      system,
      ...
    }:
    inputs.nixpkgs.lib.optionalAttrs (builtins.match ".*-linux" system != null) (
      let
        nv = import (inputs.nv + "/nv.nix") { pkgs = pkgsUnstable; };
      in
      {
        devShells.nv = pkgs.mkShell { packages = [ nv ]; };

        checks.nv-command = pkgs.runCommand "nv-command" { nativeBuildInputs = [ nv ]; } ''
          command -v nv >/dev/null
          nv --headless -u NONE '+lua assert(vim.env.NVIM_APPNAME == "nv")' +qa
          touch "$out"
        '';
      }
    );
}
