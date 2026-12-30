# HP control center (omen-gui, omen-cli) with its root daemon and patched hp-wmi,
# which adds platform_profile and fan control on boards mainline hp-wmi lacks.
{
  config,
  lib,
  options,
  ...
}: {
  options.roles.omenSpace.enable = lib.mkEnableOption "OMEN Space control center for HP OMEN and Victus laptops";

  config = lib.mkIf config.roles.omenSpace.enable (lib.mkMerge [
    {
      omninix.requirements = [
        {
          by = "roles.omenSpace";
          option = "programs.omen-space";
          module = "omen-space's NixOS module (inputs.omen-space.nixosModules.default)";
        }
      ];

      omninix.persistence.directories = ["/etc/omen-space" "/var/lib/omen-space-daemon"];
    }

    (lib.optionalAttrs (options ? programs.omen-space) {
      programs.omen-space.enable = true;
    })
  ]);
}
