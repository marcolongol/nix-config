# HP control center (omen-gui, omen-cli) with its root daemon and patched hp-wmi.
# Board 8EDF isn't in mainline hp-wmi; the patched one adds platform_profile and fan control.
# Not using nixosModules.default until its driver builds (omenspace/omen-space#597); the warning below says when.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  inherit (config.boot.kernelPackages) kernel;
  omen-space = inputs.omen-space.packages.${pkgs.stdenv.hostPlatform.system}.default;
  hp-wmi-omen = pkgs.stdenv.mkDerivation {
    pname = "hp-wmi-omen-space";
    version = "${omen-space.version}-${kernel.version}";
    src = inputs.omen-space;
    sourceRoot = "source/driver";
    nativeBuildInputs = kernel.moduleBuildDependencies;
    makeFlags =
      kernel.commonMakeFlags
      ++ [
        "-C"
        "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
        "M=$(PWD)"
        # Leaves out hp-omen-extra (RGB), which 8EDF can't use (omen-space#394).
        "obj-m=hp-wmi.o"
      ];
    buildFlags = ["modules"];
    # External modules install to updates/, which depmod prefers over the in-tree hp-wmi.
    installFlags = ["INSTALL_MOD_PATH=${placeholder "out"}"];
    installTargets = ["modules_install"];
    meta.license = lib.licenses.gpl2Only;
  };
in {
  warnings =
    lib.optional
    (!lib.hasInfix "makeFlags = (kernel.makeFlags" (builtins.readFile "${inputs.omen-space}/flake.nix"))
    "omen-space#597 looks fixed: replace hosts/nixos-omen/omen-space.nix with inputs.omen-space.nixosModules.default, keeping the persistence and blacklisting hp-omen-extra.";

  boot.extraModulePackages = [hp-wmi-omen];

  environment.systemPackages = [omen-space];
  services.dbus.packages = [omen-space];
  systemd.packages = [omen-space];
  systemd.services.omen-space-daemon = {
    wantedBy = ["multi-user.target"];
    # powerprofilesctl talks to TLP's power-profiles-daemon API; the others are for network shaping.
    path = with pkgs; [power-profiles-daemon iproute2 nftables];
  };
  # Named in the D-Bus policy; wheel already has access.
  users.groups.omen-hw = {};

  omninix.persistence.directories = ["/etc/omen-space" "/var/lib/omen-space-daemon"];
}
