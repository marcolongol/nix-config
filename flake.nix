{
  description = "Lucas's NixOS hosts and Home Manager config, built on omninix";

  inputs = {
    # Base: everything else follows these.
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    systems.url = "github:nix-systems/default/future-26.11";

    # Followed by omninix and other inputs.
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    omninix = {
      url = "github:marcolongol/omninix/release-26.11";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };

    # Leaves on nixpkgs + home-manager.
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Leaves on nixpkgs.
    comin = {
      url = "github:nlewo/comin";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
      };
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixievim = {
      url = "github:marcolongol/nixievim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.blood-nix.follows = "blood-nix";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      # Fork with the SDDM target until it lands upstream (nix-community/stylix#74).
      url = "github:marcolongol/stylix/sddm-target";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # HP control center + patched hp-wmi.
    omen-space = {
      url = "github:omenspace/omen-space";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.inputs.systems.follows = "systems";
      };
    };

    # Claude Code plugins/skills: plain repos without flake.nix.
    claude-angular-skills = {
      url = "github:oguzhan18/angular-ecosystem-skills";
      flake = false;
    };

    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };

    claude-ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };

    claude-ui-ux-pro-max = {
      url = "github:nextlevelbuilder/ui-ux-pro-max-skill";
      flake = false;
    };

    # Agent skill for the Blood language.
    blood-nix = {
      url = "github:grisetio/blood-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Renovate bumps the version (npm datasource) and re-locks; drop once nixpkgs keeps up.
    claude-code-manifest = {
      url = "file+https://downloads.claude.ai/claude-code-releases/2.1.358/manifest.zst.json";
      flake = false;
    };
  };

  outputs = {
    flake-parts,
    omninix,
    systems,
    ...
  } @ inputs:
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [omninix.flakeModules.default ./modules/flake];

      systems = import systems;

      omninix = {
        hostsDir = ./hosts;
        rolesDir = ./roles;
        usersDir = ./users;
        profilesDir = ./profiles;
        nixosModulesDir = ./modules/nixos;
        homeModulesDir = ./modules/home;
        overlaysDir = ./overlays;
        packagesDir = ./packages;
        allowUnfree = true;
        # Picked by name, so roles omninix adds later don't appear here unasked.
        extraRoles = {
          impermanent = omninix.roles.impermanent;
          sops = omninix.roles.sops;
        };
        extraProfiles = {
          sops = omninix.profiles.sops;
        };
        # comin's and nixievim's modules read pkgs.comin and pkgs.nixievim,
        # which nixpkgs doesn't ship.
        extraOverlays = {
          comin = inputs.comin.overlays.default;
          nixievim = inputs.nixievim.overlays.packages;
        };
        # Third-party modules, imported into every host / every user. They're
        # inert until configured.
        extraNixosModules = {
          disko = inputs.disko.nixosModules.disko;
          impermanence = inputs.impermanence.nixosModules.impermanence;
          stylix = inputs.stylix.nixosModules.stylix;
          comin = inputs.comin.nixosModules.comin;
          nix-index = inputs.nix-index-database.nixosModules.nix-index;
          sops = inputs.sops-nix.nixosModules.sops;
          omen-space = inputs.omen-space.nixosModules.default;
        };
        extraHomeModules = {
          nixievim = inputs.nixievim.homeModules.default;
          zen-browser = inputs.zen-browser.homeModules.beta;
          sops = inputs.sops-nix.homeManagerModules.sops;
        };
      };
    };
}
