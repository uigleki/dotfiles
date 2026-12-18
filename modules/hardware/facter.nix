{
  perSystem =
    { lib, pkgs, ... }:
    let
      # The report may only say which hardware the machine is made of: identifiers, classes, and the kernel modules driving it.
      reduce = pkgs.writeTextFile {
        name = "facter-reduce.jq";
        text = builtins.readFile ./facter-reduce.jq;
        checkPhase = ''${lib.getExe pkgs.jq} --from-file "$target" <<< '{"hardware": {}}' '';
      };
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

        # A USB drive or dongle plugged in while it runs is reported like built-in hardware.
        text = ''
          host=$1
          target=''${2:-$host}

          if [[ $host == "$HOSTNAME" ]]; then
            report=$(run0 nixos-facter)
          else
            ssh -t "$target" 'sudo nix run nixpkgs#nixos-facter > ~/facter.json'
            report=$(ssh "$target" 'cat ~/facter.json && rm ~/facter.json')
          fi

          jq --from-file ${reduce} <<< "$report" > "$(git rev-parse --show-toplevel)/modules/hosts/$host.facter.json"
        '';
      };
    };

  nixos.modules.base = {
    hardware.facter.detected = {
      # It turns on DHCP for every detected NIC; hosts declare their own networking.
      dhcp.enable = false;
      # It loads GPU drivers into the initrd, and enables graphics for any monitor, a VPS's virtual one included.
      graphics.enable = false;
    };
  };
}
