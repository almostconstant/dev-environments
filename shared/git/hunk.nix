{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      devShells.hunk = pkgs.mkShell { packages = [ inputs.llm-agents.packages.${system}.hunk ]; };
    };
}
