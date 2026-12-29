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
      policies.ExtensionSettings."thunderai@micz.it" = {
        install_url = "https://addons.thunderbird.net/thunderbird/downloads/latest/thunderai/latest.xpi";
        installation_mode = "normal_installed";
      };
    };

    omninix.persistence.directories = [".thunderbird"];
  };
}
