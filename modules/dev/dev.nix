{
  homeManager.modules = {
    base = {
      home.preservation."/persist".directories = [ ".config/gh" ]; # the login token

      programs.gh = {
        enable = true;
        settings.telemetry = "disabled";
      };
    };

    android.home.preservation."/cache".directories = [
      ".android" # debug keystore and ADB keys
      ".gradle"
    ];

    dart.home = {
      file.".config/flutter/tool_state".text = builtins.toJSON { is-bot = false; };

      preservation."/cache".directories = [
        ".dart-tool" # the opt-out written by `dart --disable-analytics`
        ".dartServer"
        ".pub-cache"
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

    rust.home.preservation."/cache".directories = [ ".cargo" ];
  };
}
