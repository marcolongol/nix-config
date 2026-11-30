# 4-zone keyboard RGB: mainline hp-wmi (up to 7.3) has no RGB support, so swap in ThijnBr's patched hp-wmi.
# Zones appear as /sys/class/leds/hp-wmi::zone00..zone03 (multi_intensity = "R G B").
{
  config,
  pkgs,
  ...
}: let
  inherit (config.boot.kernelPackages) kernel;
  hp-wmi-rgb = pkgs.stdenv.mkDerivation {
    pname = "hp-wmi-rgb";
    version = "0-unstable-2026-10-30-${kernel.version}";
    src = pkgs.fetchFromGitHub {
      owner = "ThijnBr";
      repo = "hp-victus-linux-module";
      rev = "02cacbc68f78c75ad0c2a01d4c771334eb3c2419";
      hash = "sha256-NRl8JH5mWFe96C5UtTfpOGgPf6dx0Ze00BWflVylWNg=";
    };
    sourceRoot = "source/src";
    nativeBuildInputs = kernel.moduleBuildDependencies;
    makeFlags =
      kernel.commonMakeFlags
      ++ [
        "-C"
        "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
        "M=$(PWD)"
      ];
    buildFlags = ["modules"];
    # External modules install to updates/, which depmod prefers over the in-tree hp-wmi.
    installFlags = ["INSTALL_MOD_PATH=${placeholder "out"}"];
    installTargets = ["modules_install"];
    meta.license = pkgs.lib.licenses.gpl2Only;
  };
in {
  boot.extraModulePackages = [hp-wmi-rgb];
}
