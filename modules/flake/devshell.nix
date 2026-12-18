{
  perSystem =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # Merged across modules into the default dev shell, so each module brings its own tools.
      options.devshell = {
        inputsFrom = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
        };

        packages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
        };

        shellHook = lib.mkOption {
          type = lib.types.lines;
          default = "";
        };
      };

      config = {
        devShells.default = pkgs.mkShell { inherit (config.devshell) inputsFrom packages shellHook; };
        devshell.packages = [ pkgs.nixd ];
      };
    };
}
