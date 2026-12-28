{
  config,
  lib,
  ...
}: {
  options.profiles.mail.enable = lib.mkEnableOption "Thunderbird with accounts from accounts.email";

  config = lib.mkIf config.profiles.mail.enable {
    programs.thunderbird = {
      enable = true;
      profiles.default.isDefault = true;
    };

    omninix.persistence.directories = [".thunderbird"];
  };
}
