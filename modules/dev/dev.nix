{
  homeManager.modules.base =
    { pkgs, ... }:
    {
      home = {
        packages = with pkgs; [
          nodejs-slim
          pnpm
        ];

        persistence = {
          "/cache".directories = [
            ".local/share/pnpm"
            ".local/share/uv"
            ".local/state/pnpm"
          ];

          "/persist".directories = [ ".config/gh" ]; # the login token
        };
      };

      programs = {
        gh = {
          enable = true;
          settings.telemetry = "disabled";
        };

        uv.enable = true;
      };
    };
}
