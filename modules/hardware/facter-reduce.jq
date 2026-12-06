def keep($keys): with_entries(select(.key | IN($keys[])));

def cpu: keep(["architecture", "vendor_name", "family", "model", "stepping", "features"]);

def device:
  keep(["base_class", "sub_class", "pci_interface", "bus_type", "vendor", "sub_vendor", "device", "sub_device", "revision", "driver_modules"])
  | (.vendor, .sub_vendor, .device, .sub_device, .revision | objects) |= keep(["hex", "value"]);

{
  version,
  system,
  virtualisation,
  uefi: (.uefi // { } | keep(["supported"])),
  smbios: (.smbios // { } | keep(["board", "system"]) | map_values(keep(["manufacturer", "product", "version"]))),
  hardware: (
    .hardware
    | { system: (.system // { } | keep(["form_factor"])) } + (
        del(.network_interface)
        | with_entries(
            .key as $class
            | select(.value | arrays)
            | .value |= (map(if $class == "cpu" then cpu else device end) | unique)
          )
      )
  )
}
