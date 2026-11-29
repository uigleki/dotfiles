{
  homeManager.modules.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      declaredSettings = (pkgs.formats.json { }).generate "cryptomator-settings.json" {
        autoCloseVaults = true;
        showTrayIcon = false;
      };
    in
    {
      home = {
        # the same file holds the vault list and window geometry, so only the declared keys are enforced on it
        activation.cryptomatorSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${pkgs.writeShellScript "merge-cryptomator-settings" ''
            set -eu
            mkdir -p ${lib.escapeShellArg "${config.xdg.configHome}/Cryptomator"}
            target=${lib.escapeShellArg "${config.xdg.configHome}/Cryptomator/settings.json"}
            touch "$target"
            merged=$(${lib.getExe pkgs.jq} -s add "$target" ${declaredSettings})
            printf '%s\n' "$merged" > "$target"
          ''}
        '';

        packages = [ pkgs.cryptomator ];

        persistence."/persist".directories = [
          ".config/Cryptomator"
          ".local/share/Cryptomator"
        ];
      };
    };
}
