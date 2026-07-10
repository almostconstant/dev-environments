_:
{
  perSystem =
    { pkgs, pkgsUnstable, ... }:
    let
      neovimRuntime = pkgsUnstable.wrapNeovimUnstable pkgsUnstable.neovim-unwrapped {
        extraName = "-dev-env";
        withRuby = true;
        withPython3 = true;

        # Keep the dev-shell runtime independent from Home Manager config.
        wrapRc = false;
      };
    in
    {
      devShells.neovim = pkgs.mkShell {
        packages = [
          neovimRuntime
          pkgs.tree-sitter
          pkgs.nil
          pkgs.gopls
          pkgs.rust-analyzer
        ];
      };
    };

  # Keep the shared Home Manager module name stable; the realm owns init.lua.
  flake.homeModules.neovim = { };

}
