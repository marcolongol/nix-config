# Log in with a YubiKey: its FIDO2 PIN and a touch at the greeter, lock screen, sudo and polkit.
# Any password the user has stays as fallback; leave it unset to make the YubiKey the only way in.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.roles.yubikeyLogin;
  # One origin for every host, so a key is registered once; changing it voids every registration.
  origin = "pam://nix-config";
in {
  options.roles.yubikeyLogin = {
    enable = lib.mkEnableOption "logging in with a YubiKey's FIDO2 PIN and a touch";
    credentials = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.str);
      default = {};
      example = {alice = ["<keyHandle>,<publicKey>,es256,+presence+pin"];};
      description = "FIDO2 credentials per user, one per YubiKey, from `pamu2fcfg -n -N -o ${origin} -i ${origin}` without the leading colon. They are public.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.all (userName: (cfg.credentials.${userName} or []) != []) config.omninix.activeUsers;
        message = "roles.yubikeyLogin needs a credential in roles.yubikeyLogin.credentials for every active user, or they could be locked out.";
      }
    ];

    security.pam = {
      u2f = {
        enable = true;
        settings = {
          authfile = pkgs.writeText "u2f-mappings" (lib.concatStringsSep "\n" (lib.mapAttrsToList (userName: credentials: lib.concatStringsSep ":" ([userName] ++ credentials)) cfg.credentials));
          inherit origin;
          appid = origin;
          pinverification = 1;
        };
      };
      # A remote login must never prompt for the key plugged in here.
      services.sshd.u2f.enable = false;
    };

    # FIDO2 login starts pcscd, which locks GnuPG's own card driver out; share the card through pcscd instead.
    services.pcscd.enable = true;
    home-manager.sharedModules = [
      {
        programs.gpg = {
          enable = true;
          scdaemonSettings.disable-ccid = true;
        };
      }
    ];
  };
}
