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

      mergers = {
        ini = ''${lib.getExe pkgs.crudini} --ini-options=nospace --merge "$1" < "$2"'';
        json = deepMerge (lib.getExe pkgs.jq);
        toml = deepMerge "${lib.getExe' pkgs.yq "tomlq"} -t";
      };

      mergeScript = lib.mapAttrs (
        format: merge:
        pkgs.writeShellScript "merge-${format}-settings" ''
          set -eu
          umask 077
          mkdir -p "$(dirname "$1")"
          touch "$1"
          ${merge}
        ''
      ) mergers;

      cfg = config.home.mutableSettings;
    in
    {
      options.home.mutableSettings = lib.mkOption {
        default = { };
        description = ''
          Settings merged into files the application also writes, keyed by absolute path.
          Declared keys win and undeclared keys stay writable, so a key removed here
          stays in the file until deleted by hand.
        '';
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              format = lib.mkOption { type = lib.types.enum (lib.attrNames mergers); };
              settings = lib.mkOption { inherit (pkgs.formats.json { }) type; };
            };
          }
        );
      };

      config.home.activation.mutableSettings = lib.mkIf (cfg != { }) (
        lib.hm.dag.entryAfter [ "writeBoundary" ] (
          lib.concatLines (
            lib.mapAttrsToList (
              path:
              { format, settings }:
              "run ${mergeScript.${format}} ${lib.escapeShellArg path} ${
                (pkgs.formats.${format} { }).generate (baseNameOf path) settings
              }"
            ) cfg
          )
        )
      );
    };
}
