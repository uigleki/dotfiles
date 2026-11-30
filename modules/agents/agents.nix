{
  homeManager.modules.base =
    { pkgs, ... }:
    {
      home = {
        # used by coding agents
        packages = with pkgs; [
          # keep-sorted start
          bc
          imagemagick
          nodejs-slim
          poppler-utils
          psmisc
          python3Packages.trafilatura
          tree
          unzip
          # keep-sorted end
        ];

        persistence = {
          "/cache".directories = [
            ".local/bin" # coding agents update themselves and link their binaries here
            ".local/share/pnpm"
            ".local/share/uv"
            ".local/state/pnpm"
          ];

          "/persist".directories = [ ".agents" ]; # skills shared by Claude Code and Codex
        };
      };

      programs = {
        pnpm.enable = true;
        uv.enable = true;
      };

      xdg.localBinInPath = true;
    };
}
