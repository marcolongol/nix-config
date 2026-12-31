{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  # YubiKey FIDO2 credentials from each active user's pubkeys.nix, in pam_u2f's file format.
  u2fMappings =
    lib.concatMapStringsSep "\n" (userName: let
      pubkeysPath = inputs.self + "/users/${userName}/pubkeys.nix";
      credentials = lib.optionals (builtins.pathExists pubkeysPath) ((import pubkeysPath).u2f or []);
    in
      lib.concatStringsSep ":" ([userName] ++ credentials))
    config.omninix.activeUsers;
in {
  # Only on hosts with repo users.
  config = lib.mkIf (config.omninix.activeUsers != []) {
    users.users = lib.genAttrs config.omninix.activeUsers (userName: {
      openssh.authorizedKeys.keys = let
        pubkeysPath = inputs.self + "/users/${userName}/pubkeys.nix";
      in
        lib.optionals (builtins.pathExists pubkeysPath)
        [(import pubkeysPath).ssh.publicKey];
    });

    # SDDM reads <FacesDir>/<user>.face.icon; FacesDir is /run/current-system/sw/share/sddm/faces.
    environment.systemPackages =
      lib.concatMap (userName: let
        avatar = inputs.self + "/users/${userName}/avatar.png";
      in
        lib.optional (builtins.pathExists avatar) (pkgs.runCommandLocal "sddm-face-${userName}" {} ''
          install -Dm644 ${avatar} $out/share/sddm/faces/${userName}.face.icon
        ''))
      config.omninix.activeUsers;

    # GPG auth subkey on YubiKey via pam_ssh_agent_auth, checked against authorized_keys.d; password is fallback.
    security.pam.sshAgentAuth.enable = true;

    # YubiKey PIN and touch, on hosts that set security.pam.u2f.enable; password is fallback.
    security.pam.u2f.settings = {
      authfile = pkgs.writeText "u2f-mappings" u2fMappings;
      # Fixed instead of the hostname, so one registration works on every host.
      origin = "pam://nix-config";
      appid = "pam://nix-config";
      pinverification = 1;
    };

    security.pam.services = {
      # Only where an agent exists; login and sddm run before one starts, so it always failed there.
      sudo.sshAgentAuth = true;
      # hyprlock tries the agent once, as it locks, which would only delay the PIN prompt.
      hyprlock.sshAgentAuth = !config.security.pam.u2f.enable;
      # A remote login must never prompt for the key plugged in here.
      sshd.u2f.enable = false;
    };

    # sudo must run PAM for the touch-to-auth path; roles/common.nix asserts this.
    security.sudo.wheelNeedsPassword = true;
  };
}
