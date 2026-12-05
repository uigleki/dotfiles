{
  nixos.modules.base = {
    hardware.facter.detected = {
      # it turns on DHCP for every detected NIC; hosts declare their own networking
      dhcp.enable = false;
      # it loads GPU drivers into the initrd, and enables graphics for any monitor, a VPS's virtual one included
      graphics.enable = false;
    };
  };

  perSystem =
    { pkgs, ... }:
    let
      # identifiers found in reports so far; NixOS's facter modules read none of them
      sanitize = pkgs.writeText "facter-sanitize.jq" ''
        walk(
          if type == "object" then
            del(.serial)
            | if .unix_device_names then
                .unix_device_names |= map(select(test("^/dev/disk/by-(id|label|partlabel|partuuid|uuid)/") | not))
              end
            | if .resources then
                .resources |= map(select(.type | IN("hwaddr", "phwaddr") | not))
              end
          end
        )
      '';
    in
    {
      packages.facter-report = pkgs.writeShellApplication {
        name = "facter-report";

        runtimeInputs = with pkgs; [
          git
          jq
          nixos-facter
          openssh
        ];

        # the report is published with the flake, so it may hold only what every unit of the same model shares;
        # review each new report for anything else, such as attached peripherals or identifiers sanitize does not know
        text = ''
          host=$1
          target=''${2:-$host}

          if [[ $host == "$HOSTNAME" ]]; then
            report=$(run0 nixos-facter)
          else
            ssh -t "$target" 'sudo nix run nixpkgs#nixos-facter > ~/facter.json'
            report=$(ssh "$target" 'cat ~/facter.json && rm ~/facter.json')
          fi

          jq --from-file ${sanitize} <<< "$report" > "$(git rev-parse --show-toplevel)/modules/hosts/$host.facter.json"
        '';
      };
    };
}
