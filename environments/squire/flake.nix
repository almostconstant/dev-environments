{
  description = "Squire: experimental minimal realm-operations environment";

  inputs = {
    # Reuse the Monarch security pin for the eMudhra trust-store fixes.
    nixpkgs.url = "github:NixOS/nixpkgs/8e22aec24d4780569062db1ffd18a0ac69219b21";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ ./default.nix ];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      perSystem =
        { pkgs, ... }:
        {
          formatter = pkgs.nixfmt;
        };
    };
}
