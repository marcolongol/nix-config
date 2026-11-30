# Board 8EDF isn't in mainline hp-wmi, so no platform_profile; omen-space's patched hp-wmi adds it (and fan control).
# Only hp-wmi is built: on 8EDF the hp-omen-extra RGB module turns the keyboard backlight off (omen-space#394).
{
  config,
  pkgs,
  ...
}: let
  inherit (config.boot.kernelPackages) kernel;
  hp-wmi-omen = pkgs.stdenv.mkDerivation {
    pname = "hp-wmi-omen-space";
    version = "2.6.2-${kernel.version}";
    src = pkgs.fetchFromGitHub {
      owner = "yunusemreyl";
      repo = "omen-space";
      rev = "v2.6.2";
      hash = "sha256-xv4gxDSqGrh6VhMIOcp6Msoa8qwRqwdYBwZDHczLfrk=";
    };
    sourceRoot = "source/driver";
    nativeBuildInputs = kernel.moduleBuildDependencies;
    makeFlags =
      kernel.commonMakeFlags
      ++ [
        "-C"
        "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
        "M=$(PWD)"
        # Overrides the Makefile's obj-m list, leaving hp-omen-extra out.
        "obj-m=hp-wmi.o"
      ];
    buildFlags = ["modules"];
    # External modules install to updates/, which depmod prefers over the in-tree hp-wmi.
    installFlags = ["INSTALL_MOD_PATH=${placeholder "out"}"];
    installTargets = ["modules_install"];
    meta.license = pkgs.lib.licenses.gpl2Only;
  };
in {
  boot.extraModulePackages = [hp-wmi-omen];
}
