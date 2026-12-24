# Site configuration for these machines: the personal values that the shared
# roles leave to the flake using them. Set on upstream options where they exist.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  # Wallpaper rotation: deterministic pick from ./wallpapers/ based on flake
  # lastModified. Each comin sync produces a new timestamp -> new index ->
  # different wallpaper + theme. Pure-Nix friendly, no runtime daemon.
  wallpaperDir = inputs.self + "/wallpapers";
  wallpaperFiles = lib.pipe (builtins.readDir wallpaperDir) [
    (lib.filterAttrs (n: t:
      t
      == "regular"
      && builtins.any (ext: lib.hasSuffix ext (lib.toLower n)) [".jpg" ".jpeg" ".png" ".webp"]))
    lib.attrNames
    (builtins.sort builtins.lessThan)
  ];
  wallpaperIndex = lib.mod inputs.self.lastModified (builtins.length wallpaperFiles);
  selectedWallpaper = wallpaperDir + "/${builtins.elemAt wallpaperFiles wallpaperIndex}";
in {
  config = lib.mkMerge [
    (lib.mkIf config.roles.common.enable {
      time.timeZone = "America/New_York";

      # Without a regdomain, non-Intel Wi-Fi (MT7925 on nixos-omen) treats 5 GHz as passive-only and sits on 2.4 GHz.
      hardware.wirelessRegulatoryDatabase = true;
      boot.extraModprobeConfig = ''
        options cfg80211 ieee80211_regdom="US"
      '';

      # Announce this host on the LAN (<host>.local).
      services.avahi.settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
      };

      programs.nh.flake = "/home/lucas/Personal/nix-config";

      # GitOps: comin pulls main and switches this host, as root, so it only
      # deploys commits signed by my YubiKey key.
      services.comin = {
        enable = true;
        gpgPublicKeyPaths = ["${pkgs.writeText "lucas-gpg.asc" (import ../../../users/lucas/pubkeys.nix).gpg.publicKey}"];
        remotes = [
          {
            name = "origin";
            url = "https://github.com/marcolongol/nix-config";
            branches.main.name = "main";
            # No testing-<host> branch: pushing one would deploy it too.
            branches.testing.name = "";
          }
        ];
      };
      # Last deployed commit: comin's guard against rollbacks and rewritten
      # history, which the root wipe would otherwise reset on every boot.
      omninix.persistence.directories = ["/var/lib/comin"];
    })

    (lib.mkIf config.roles.desktop.enable {
      stylix.image = selectedWallpaper;

      programs.surfshark.enable = true;

      # Let the 1Password extension in zen talk to the desktop app.
      environment.etc = {
        "1password/custom_allowed_browsers" = {
          text = ''
            .zen-wrapped
            zen
          '';
          mode = "0755";
        };
      };
    })

    # Work VPN only on desktops where some user has the worker profile.
    (lib.mkIf (config.roles.desktop.enable && lib.any (u: config.home-manager.users.${u}.profiles.worker.enable) config.omninix.activeUsers) {
      programs.harmony-sase = {
        enable = true;
        # TEMPORARY: macOS-only server-side posture profile hits Linux too.
        # Remove once the admin-console profile is corrected.
        spoofDpcFiles = ["/dev/null/MacOS_Prohibited_on_TEOCO_VPN"];
      };

      # Harmony SASE disables IPv6 on login and never restores it, so NM retries link-local every 2s; LAN is v4-only.
      networking.enableIPv6 = false;
      boot.kernelParams = ["ipv6.disable=1"];
    })

    (lib.mkIf config.roles.desktop.enable {
      # Harmony SASE session/auth (Cookies, Local Storage); without it the wiped root forces a re-login every boot.
      # Gated on the user's own profile: a host-level condition here would make sharedModules depend on itself.
      home-manager.sharedModules = [
        ({config, ...}: {
          omninix.persistence.directories = lib.mkIf config.profiles.worker.enable [
            ".config/Perimeter81"
            ".config/Harmony SASE"
          ];
        })
      ];
    })

    (lib.mkIf config.roles.docker.enable (let
      # Dev servers on the host that containers call back into (k3d pods ->
      # Prefect UI :4200, …). Open only on docker bridges, not on the LAN.
      devPorts = {
        allowedTCPPortRanges = [
          {
            from = 3000;
            to = 3010;
          }
          {
            from = 4200;
            to = 4210;
          }
        ];
      };
    in {
      # br-+ is k3d's (user-defined) networks, docker0 the default bridge.
      networking.firewall.interfaces = {
        "br-+" = devPorts;
        docker0 = devPorts;
      };
      assertions = [
        {
          # `+` is an iptables wildcard; the nftables firewall takes names literally.
          assertion = !config.networking.nftables.enable;
          message = "site.nix's docker bridge ports rely on the iptables firewall (br-+ wildcard)";
        }
      ];
    }))

    (lib.mkIf config.roles.gaming.enable {
      roles.gaming.openFirewall = true;
    })

    (lib.mkIf config.roles.nfsClient.enable {
      roles.nfsClient = {
        server = "nas.marcolongo.dev:/volume1";
        shares = ["Documents" "Media" "Shared"];
      };
    })

    # Syncthing in the homelab cluster; a new host is approved once at syncthing.marcolongo.dev.
    (lib.mkIf config.roles.syncthing.enable {
      roles.syncthing = {
        hub = {
          id = "KBEQPFR-MIKC2CY-GK4BNIU-CFEI2K7-ZJYGLLF-XPBX67Y-HLEIRAZ-AX5JDAE";
          addresses = ["tcp://sync.marcolongo.dev:22000" "quic://sync.marcolongo.dev:22000" "dynamic"];
        };
        folders = ["Sync"];
      };
    })

    # OPNsense WireGuard instance `Home`; each host needs a peer there and its key in secrets/<host>.yaml.
    (lib.mkIf config.roles.homeVpn.enable {
      roles.homeVpn = {
        endpoint = "vpn.marcolongo.dev:51820";
        publicKey = "TlPddlgpF7mKkdSjFcUNIuLHZSalvNFoTvZqYVq4vSQ=";
        # Tunnel, LAN, ThinkCluster.
        allowedIPs = ["10.200.0.0/24" "10.0.0.0/24" "10.0.10.0/23"];
        dns = ["10.0.0.1"];
        privateKeyFile = config.sops.secrets.wg-home-private-key.path;
      };
      sops.secrets.wg-home-private-key = {};
    })

    # Harmony SASE DNATs all UDP/53 to its own proxy unless marked 0x81; exempt only the home resolvers while the tunnel is up.
    (lib.mkIf (config.roles.homeVpn.enable && config.programs.harmony-sase.enable) (let
      rule = op: dns: "${pkgs.iptables}/bin/iptables -t mangle ${op} OUTPUT -d ${dns} -p udp --dport 53 -j MARK --set-mark 0x81 || true";
    in {
      networking.wg-quick.interfaces.home = {
        postUp = map (rule "-A") config.roles.homeVpn.dns;
        preDown = map (rule "-D") config.roles.homeVpn.dns;
      };
    }))
  ];
}
