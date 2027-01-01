{ config, ... }:
let
  inherit (config.user) cachix;
in
{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages = {
        build-uncached = pkgs.writeShellApplication {
          name = "build-uncached";
          runtimeInputs = [ pkgs.jq ];

          text = ''
            host=.#nixosConfigurations.$1
            work=$(mktemp --directory)

            export NIX_CONFIG="
              extra-substituters = https://${cachix.name}.cachix.org
              extra-trusted-public-keys = ${cachix.publicKey}
            "

            unfree=$(nix eval --json "$host.pkgs.config.allowUnfreePackages")

            # Only the derivations to build end in .drv, not the paths to fetch
            nix build --dry-run "$host.config.system.build.toplevel" 2>&1 | tee >(cat >&2) |
              grep --only-matching '/nix/store/.*\.drv$' | nix derivation show --stdin |
              jq --argjson unfree "$unfree" --from-file ${./uncached.jq} > "$work/drvs"

            jq --raw-output '.unfree[]' "$work/drvs" > "$work/unfree"
            jq --raw-output '.build[]' "$work/drvs" > "$work/build"

            # Without input, --stdin builds the flake's default package
            [[ -s $work/build ]] || exit 0
            nix build --stdin --no-link --print-build-logs --print-out-paths < "$work/build" > "$work/built"

            # Pushing a path pushes its closure. No pipe into grep: its early exit would count as no match.
            while read -r path; do
              nix path-info --recursive "$path" > "$work/closure"
              grep --quiet --fixed-strings --file "$work/unfree" "$work/closure" || echo "$path"
            done < "$work/built"
          '';
        };

        push-cachix = pkgs.writeShellApplication {
          name = "push-cachix";
          runtimeInputs = [ pkgs.cachix ];
          text = "xargs --no-run-if-empty cachix push ${lib.escapeShellArg cachix.name}";
        };
      };
    };
}
