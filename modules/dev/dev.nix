{
  homeManager.modules = {
    base = {
      home.persistence."/persist".directories = [ ".config/gh" ]; # the login token

      programs.gh = {
        enable = true;
        settings.telemetry = "disabled";
      };
    };

    android.home.persistence."/cache".directories = [
      ".android" # debug keystore and ADB keys
      ".gradle"
    ];

    dart.home = {
      file.".config/flutter/tool_state".text = builtins.toJSON { is-bot = false; };

      persistence."/cache".directories = [
        ".dart-tool" # the opt-out written by `dart --disable-analytics`
        ".dartServer"
        ".pub-cache"
      ];
    };

    go.home = {
      file.".config/go/telemetry/mode".text = "off";
      persistence."/cache".directories = [ "go" ];
    };

    godot.home.persistence."/cache".directories = [
      ".config/godot"
      ".local/share/godot"
    ];

    rust.home.persistence."/cache".directories = [ ".cargo" ];
  };
}
