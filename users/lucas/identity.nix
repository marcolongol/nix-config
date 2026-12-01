{pkgs, ...}: let
  pubKeys = import ./pubkeys.nix;
  gpgPubKey = pkgs.writeText "lucas-gpg-pubkey.asc" pubKeys.gpg.publicKey;
in {
  programs = {
    gpg = {
      enable = true;
      publicKeys = [
        {
          source = gpgPubKey;
          trust = "ultimate";
        }
      ];
    };

    git.settings = {
      user = {
        name = "Lucas Marcolongo";
        email = "lucas@marcolongo.dev";
        signingKey = pubKeys.gpg.fingerprint;
      };
      commit.gpgSign = true;
    };

    # settings replaces matchBlocks; keys are upstream ssh_config directives.
    ssh.settings."github.com".User = "git";
  };
}
