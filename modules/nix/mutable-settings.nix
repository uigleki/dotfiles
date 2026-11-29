{
  homeManager.modules.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      deepMerge = tool: ''
        merged=$(${tool} -s 'reduce .[] as $x ({}; . * $x)' "$1" "$2")
        printf '%s\n' "$merged" > "$1"
      '';

      formats =
        lib.mapAttrs
          (name: merge: {
            format = pkgs.formats.${name} { };
            script = pkgs.writeShellScript "merge-${name}-settings" ''
              set -eu
              mkdir -p "''${1%/*}"
              touch "$1"
              ${merge}
            '';
          })
          {
            ini = ''${lib.getExe pkgs.crudini} --ini-options=nospace --merge "$1" < "$2"'';
            json = deepMerge (lib.getExe pkgs.jq);
            toml = deepMerge "${lib.getExe' pkgs.yq "tomlq"} -t";
          };

      cfg = config.mutableSettings;
    in
    {
      options.mutableSettings = lib.mkOption {
        default = { };
        description = ''
          Settings merged into files the application also writes, keyed by absolute path.
          Declared keys win and undeclared keys stay writable, so a key removed here
          stays in the file until deleted by hand.
        '';
        type = lib.types.attrsOf (
          lib.types.submodule (
            { config, ... }:
            {
              options = {
                format = lib.mkOption { type = lib.types.enum (lib.attrNames formats); };
                mode = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  example = "0600";
                  description = "Permissions set on the file on every activation; null leaves them to the application.";
                };
                settings = lib.mkOption { inherit (formats.${config.format}.format) type; };
              };
            }
          )
        );
      };

      config.home.activation.mutableSettings = lib.mkIf (cfg != { }) (
        lib.hm.dag.entryAfter [ "writeBoundary" ] (
          lib.concatLines (
            lib.mapAttrsToList (
              path:
              {
                format,
                mode,
                settings,
              }:
              let
                f = formats.${format};
              in
              "run ${f.script} ${lib.escapeShellArg path} ${f.format.generate (baseNameOf path) settings}"
              + lib.optionalString (mode != null) "\nrun chmod ${mode} ${lib.escapeShellArg path}"
            ) cfg
          )
        )
      );
    };
}
