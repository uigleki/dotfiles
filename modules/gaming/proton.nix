let
  name = "Proton-CachyOS";
  package = pkgs: pkgs.unstable.proton-cachyos-bin;
  heroicDir = ".config/heroic";
  toolDir = "${heroicDir}/tools/proton/${name}";
in
{
  nixos.modules.desktop =
    { pkgs, ... }:
    {
      # A fixed link in compatibilitytools.d can leave stale DLLs in prefixes after Proton updates.
      programs.steam.extraCompatPackages = [ (package pkgs) ];
    };

  homeManager.modules.desktop =
    { config, pkgs, ... }:
    {
      home = {
        file.${toolDir}.source = (package pkgs).steamcompattool;

        mutableSettings."${heroicDir}/config.json".settings.defaultSettings.wineVersion = {
          inherit name;
          bin = "${config.home.homeDirectory}/${toolDir}/proton";
          type = "proton";
        };
      };
    };
}
