{
  inputs,
  lib,
  ...
}: {
  system.stateVersion = "26.05";

  imports = [inputs.nixos-wsl.nixosModules.default];

  wsl = {
    enable = true;
    defaultUser = "lucas";
  };

  omninix.hostUsers.lucas.enable = true;

  roles = {
    common.enable = true;
    comin.enable = true;
    sops.enable = false;
  };

  # WSL owns networking and resolv.conf; disk/firmware daemons have nothing to manage.
  networking.networkmanager.enable = lib.mkForce false;

  services = {
    resolved.enable = lib.mkForce false;
    avahi.enable = lib.mkForce false;
    fwupd.enable = lib.mkForce false;
    smartd.enable = lib.mkForce false;
  };

  # Stylix has no default base16 scheme; eval fails without disabling it.
  stylix.enable = false;
}
