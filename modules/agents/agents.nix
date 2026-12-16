{
  homeManager.modules.base =
    { config, pkgs, ... }:
    {
      home = {
        # used by coding agents
        packages = with pkgs; [
          # keep-sorted start
          ffmpeg-headless
          file
          imagemagick
          jq
          nodejs-slim
          poppler-utils
          python3
          unstable.agent-browser
          unzip
          # keep-sorted end
        ];

        preservation = {
          "/cache".directories = [
            ".local/bin" # coding agents update themselves and link their binaries here
            ".local/share/pnpm"
            ".local/share/uv"
            ".local/state/pnpm"
          ];

          "/persist".directories = [
            ".agents"
            ".local/state/skills"
          ];
        };
      };

      programs = {
        pnpm.enable = true;
        uv.enable = true;
      };

      xdg = {
        # pnpm ignores its default store when it can't hard link across bind mounts
        configFile."pnpm/config.yaml".text = ''
          storeDir: ${config.programs.pnpm.pnpmHome}/store
        '';

        localBinInPath = true;
      };
    };
}
