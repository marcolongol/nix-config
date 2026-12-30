# HP control center (omen-gui, omen-cli) with its root daemon and patched hp-wmi.
# Board 8EDF isn't in mainline hp-wmi; the patched one adds platform_profile and fan control.
{inputs, ...}: {
  imports = [inputs.omen-space.nixosModules.default];

  programs.omen-space.enable = true;

  omninix.persistence.directories = ["/etc/omen-space" "/var/lib/omen-space-daemon"];
}
