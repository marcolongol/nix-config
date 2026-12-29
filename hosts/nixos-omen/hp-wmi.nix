# Board 8EDF isn't in mainline hp-wmi, so no platform_profile; omen-space's patched hp-wmi adds it (and fan control).
# Only hp-wmi is built: on 8EDF the hp-omen-extra RGB module turns the keyboard backlight off (omen-space#394).
{
  config,
  pkgs,
  ...
}: let
  inherit (config.boot.kernelPackages) kernel;
  # fetchGit needs no hash, so Renovate can bump it alone.
  src = builtins.fetchGit {
    url = "https://github.com/yunusemreyl/omen-space";
    rev = "8d34bb8625be1ab467bf3e34119e1ec28e940ee7"; # v2.8.2
    shallow = true;
  };
  hp-wmi-omen = pkgs.stdenv.mkDerivation {
    pname = "hp-wmi-omen-space";
    version = "${src.shortRev}-${kernel.version}";
    inherit src;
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
