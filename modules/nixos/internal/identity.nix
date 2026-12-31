{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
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

    # GPG auth subkey on YubiKey via pam_ssh_agent_auth, checked against authorized_keys.d; also works over SSH.
    security.pam.sshAgentAuth.enable = true;

    # Used by hosts with roles.yubikeyLogin; secrets.nix drops the password there.
    roles.yubikeyLogin.credentials = lib.genAttrs config.omninix.activeUsers (userName: let
      pubkeysPath = inputs.self + "/users/${userName}/pubkeys.nix";
    in
      lib.optionals (builtins.pathExists pubkeysPath) ((import pubkeysPath).u2f or []));

    security.pam.services = {
      # Only where an agent exists; login and sddm run before one starts, so it always failed there.
      sudo.sshAgentAuth = true;
      hyprlock = {
        # hyprlock tries the agent once, as it locks, which would only delay the PIN prompt.
        sshAgentAuth = !config.roles.yubikeyLogin.enable;
        # The password is locked there; asking for it anyway invites typing the PIN at the wrong prompt.
        unixAuth = !config.roles.yubikeyLogin.enable;
      };
    };

    # sudo must run PAM for the touch-to-auth path; roles/common.nix asserts this.
    security.sudo.wheelNeedsPassword = true;
  };
}
