# Input: `nix derivation show` of everything a host has to build
.derivations
| to_entries
| map({
    drv: "/nix/store/\(.key)",
    outputs: [.value.outputs[].path // empty],
    attrs: (.value.env + (.value.structuredAttrs // {}))
  })
| {
    # What is left is configuration files, toolchain parts that Nix prefers to assemble locally, and vendored crates
    build: map(select(.attrs | .pname and .version and .src and (.preferLocalBuild // "") == "") | .drv + "^*"),
    unfree: map(select(.attrs.pname | IN($unfree[])) | .outputs[])
  }
