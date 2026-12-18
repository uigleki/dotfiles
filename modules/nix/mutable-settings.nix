{
  homeManager.modules.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      merge = {
        json =
          path: staticSettings:
          lib.hm.generators.mkImpureConfigMerger {
            inherit pkgs path staticSettings;
            format = "json";
            empty = "{}";
            jqOperation = "$dynamic * $static";
          };

        # jaq, which mkImpureConfigMerger parses with, has no INI support.
        ini = path: staticSettings: ''
          run mkdir --parents ${lib.escapeShellArg (dirOf path)}
          run touch ${lib.escapeShellArg path}
          run ${lib.getExe pkgs.crudini} --ini-options=nospace --merge ${lib.escapeShellArg path} < ${staticSettings}
        '';
      };

      formats = lib.mapAttrs (name: _: pkgs.formats.${name} { }) merge;
    in
    {
      options.home.mutableSettings = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule (
            { config, ... }:
            {
              options = {
                format = lib.mkOption { type = lib.types.enum (lib.attrNames merge); };

                settings = lib.mkOption { inherit (formats.${config.format}) type; };
              };
            }
          )
        );
        default = { };
        description = ''
          Settings merged into files the application also writes, keyed by path relative to the home directory.
          Declared keys win and undeclared keys stay writable, so a key removed here
          stays in the file until deleted by hand.
        '';
      };

      config.home.activation.mutableSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
        lib.concatLines (
          lib.mapAttrsToList (
            path:
            { format, settings }:
            merge.${format} "${config.home.homeDirectory}/${path}" (
              formats.${format}.generate (baseNameOf path) settings
            )
          ) config.home.mutableSettings
        )
      );
    };
}
