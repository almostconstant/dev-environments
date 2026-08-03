{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      devShells.herdr = pkgs.mkShell {
        packages = [
          inputs.llm-agents.packages.${system}.herdr
        ];
      };
    };
}
