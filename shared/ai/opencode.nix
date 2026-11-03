{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      devShells.opencode = pkgs.mkShell {
        packages = [
          inputs.llm-agents.packages.${system}.opencode
        ];
      };

      devShells.opencode2 =
        let
          opencode2 = inputs.llm-agents.packages.${system}.opencode2;
        in
        pkgs.mkShell {
          packages = [
            opencode2
            (pkgs.writeShellScriptBin "opencode" ''
              exec ${opencode2}/bin/opencode2 "$@"
            '')
          ];
        };
    };
}
