# Host secrets from ./secrets, and each repo user's login password.
{
  config,
  lib,
  ...
}: let
  users = config.omninix.activeUsers;
  dir = ../../../secrets;
in {
  roles.sops = {
    enable = lib.mkDefault true;
    inherit dir;
  };

  sops.secrets = lib.listToAttrs (map (name:
      lib.nameValuePair "user-password-${name}" {
        sopsFile = dir + "/users/${name}.yaml";
        key = "hashed-password";
        neededForUsers = true;
      })
    users);

  users = lib.mkIf (users != []) {
    # The password in the config always wins; `passwd` changes don't stick.
    mutableUsers = false;
    users = lib.genAttrs users (name: {
      hashedPasswordFile = config.sops.secrets."user-password-${name}".path;
    });
  };
}
