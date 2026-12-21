{
  homeManager.modules = {
    base = {
      home.preservation."/persist".directories = [ ".config/gh" ];

      programs.gh = {
        enable = true;
        settings.telemetry = "disabled";
      };
    };

    android.home.preservation."/cache".directories = [
      ".android"
      ".gradle"
      "Android/Sdk"
    ];

    dart.home = {
      # Skips a network probe on the first run after boot; Flutter adds no subdirectory of its own when XDG_CONFIG_HOME is set.
      file.".config/tool_state".text = builtins.toJSON { is-bot = false; };

      preservation."/cache".directories = [
        ".dart-tool" # the opt-out written by `dart --disable-analytics`
        ".dartServer"
        ".pub-cache"
        "fvm"
      ];
    };

    go.home = {
      file.".config/go/telemetry/mode".text = "off";
      preservation."/cache".directories = [ "go" ];
    };

    godot.home.preservation."/cache".directories = [
      ".config/godot"
      ".local/share/godot"
    ];

    rust.home.preservation."/cache".directories = [
      ".cargo"
      ".rustup"
    ];
  };
}
