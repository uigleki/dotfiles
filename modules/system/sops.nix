{ inputs, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem =
    { pkgs, ... }:
    {
      devshell.packages = with pkgs; [
        # keep-sorted start
        age # age-keygen, for a new host's key
        mkpasswd # the hashed login password in secrets/common.yaml
        sops
        # keep-sorted end
      ];
    };

  nixos.modules.secrets = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops = {
      age = {
        # The host's identity in .sops.yaml; a host booting without it has no login password.
        keyFile = "/persist/var/lib/sops-nix/key.txt";
        # Not the SSH host key, so secrets outlive a host key rotation and need no sshd.
        sshKeyPaths = [ ];
      };

      defaultSopsFile = ../../secrets/common.yaml;
      gnupg.sshKeyPaths = [ ];
    };
  };
}
