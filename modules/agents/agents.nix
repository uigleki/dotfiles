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
          pnpm
          poppler-utils
          psmisc
          python3Packages.trafilatura
          tree
          unzip
          # keep-sorted end
        ];

        persistence = {
          "/cache".directories = [
            ".local/share/pnpm"
            ".local/share/uv"
            ".local/state/pnpm"
          ];

          "/persist".directories = [ ".agents" ]; # skills shared by Claude Code and Codex
        };
      };

      programs.uv.enable = true;
    };
}
