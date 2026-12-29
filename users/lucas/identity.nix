{pkgs, ...}: let
  pubKeys = import ./pubkeys.nix;
  gpgPubKey = pkgs.writeText "lucas-gpg-pubkey.asc" pubKeys.gpg.publicKey;
  name = "Lucas Marcolongo";
  email = "lucas@marcolongo.dev";
in {
  accounts.email.accounts."marcolongo.dev" = {
    primary = true;
    realName = name;
    address = email;
  };

  accounts.email.accounts."live.com" = {
    realName = name;
    address = "lucas_marco@live.com";
    flavor = "outlook.office365.com";
    thunderbird.enable = true;
  };

  accounts.email.accounts."teoco.com" = {
    realName = name;
    address = "lucas.marcolongo@teoco.com";
    # Domain must be uppercase until https://bugzilla.mozilla.org/show_bug.cgi?id=2111818 is fixed.
    userName = "US\\marcolongol";
    # On-prem Exchange: no public IMAP/SMTP, and EWS only takes NTLM/Negotiate.
    ews = {
      host = "mail-us.teoco.com";
      serviceDescriptionURL = "https://mail-us.teoco.com/EWS/Exchange.asmx";
      authentication = "ntlm";
      tls.enable = true;
    };
    thunderbird.enable = true;
  };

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
        inherit name email;
        signingKey = pubKeys.gpg.fingerprint;
      };
      commit.gpgSign = true;
    };

    # settings replaces matchBlocks; keys are upstream ssh_config directives.
    ssh.settings."github.com".User = "git";
  };
}
