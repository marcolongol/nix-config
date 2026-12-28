<div align="center">

# ❄️ nix-config

**My NixOS machines and Home Manager setup, as one flake.**<br>
Hyprland on the desktop, a new colour scheme with each deploy, and a root that's wiped on every boot.

[![CI](https://img.shields.io/github/actions/workflow/status/marcolongol/nix-config/check-flakes.yaml?branch=main&label=CI&style=for-the-badge)](https://github.com/marcolongol/nix-config/actions/workflows/check-flakes.yaml?query=branch%3Amain)
[![License](https://img.shields.io/github/license/marcolongol/nix-config?style=for-the-badge)](LICENSE)
[![Renovate](https://img.shields.io/badge/renovate-enabled-brightgreen?logo=renovatebot&style=for-the-badge)](https://github.com/marcolongol/nix-config/issues/49)
[![Built with Nix](https://img.shields.io/badge/built%20with-Nix-5277C3?logo=nixos&logoColor=white&style=for-the-badge)](https://nixos.org)
[![nixpkgs](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fmarcolongol%2Fnix-config%2Fmain%2Fflake.lock&query=%24.nodes.nixpkgs.original.ref&label=nixpkgs&logo=nixos&logoColor=white&color=5277C3&style=for-the-badge)](flake.nix)

[Desktop](#desktop) · [Machines](#machines) · [Layout](#layout) · [How it fits](#how-it-fits-together) · [Reuse](#reuse-my-roles) · [Secrets](#secrets) · [New machine](#adding-a-machine) · [Day to day](#day-to-day)

<img src="wallpapers/bz6aq63h656h1.jpeg" alt="Wallpaper: a snowy mountain at dusk above a lit cabin" width="100%">

</div>

It's built on [omninix](https://github.com/marcolongol/omninix), which discovers the
directories below and wires hosts, users, secrets and impermanence together.

> [!NOTE]
> It's a personal config, not a template. Borrow whatever patterns are useful. For a
> starting point of your own, use `nix flake init -t github:marcolongol/omninix`.

## Desktop

| | |
|---|---|
| **Compositor** | [Hyprland](https://hypr.land) through UWSM, configured in Lua |
| **Bar, launcher** | [Waybar](https://github.com/Alexays/Waybar), [Rofi](https://github.com/davatorium/rofi) |
| **Notifications, lock** | SwayNC, hyprlock |
| **Theme** | [Stylix](https://github.com/nix-community/stylix), palette taken from the wallpaper |
| **Terminal, shell** | [Ghostty](https://ghostty.org), zsh, [Starship](https://starship.rs), tmux |
| **Editor, browser** | [nixievim](https://github.com/marcolongol/nixievim), [Zen](https://zen-browser.app) |
| **Login, boot** | SDDM, Limine, Plymouth |

**The wallpaper sets the theme.** Each new commit picks one from [`wallpapers/`](wallpapers),
and Stylix recolours everything from the bar to the boot splash to match.

<table>
<tr>
<td><img src="wallpapers/bq2smnfeptwg1.jpeg" alt="Wallpaper: a cabin in a snowy valley"></td>
<td><img src="wallpapers/kdzlhu5ezy2h1.jpeg" alt="Wallpaper: a snowy village at night"></td>
</tr>
<tr>
<td><img src="wallpapers/sbed85x1oy3h1.jpeg" alt="Wallpaper: a stone lantern on a forest path"></td>
<td><img src="wallpapers/r3qfz5trp7yg1.jpeg" alt="Wallpaper: a wooden coffee bar"></td>
</tr>
</table>

<details>
<summary><b>⌨️ Keybinds</b></summary>
<br>

| Keys | Action |
|---|---|
| <kbd>Super</kbd> <kbd>Enter</kbd> / <kbd>F</kbd> / <kbd>E</kbd> | Terminal / browser / files |
| <kbd>Super</kbd> <kbd>Space</kbd> | App launcher |
| <kbd>Super</kbd> <kbd>Tab</kbd> | Workspace overview |
| <kbd>Super</kbd> <kbd>H</kbd> <kbd>J</kbd> <kbd>K</kbd> <kbd>L</kbd> | Move focus (<kbd>Shift</kbd> moves the window, <kbd>Ctrl</kbd> resizes it) |
| <kbd>Super</kbd> <kbd>1</kbd> … <kbd>0</kbd> | Go to workspace (<kbd>Shift</kbd> takes the window along) |
| <kbd>Super</kbd> <kbd>C</kbd> / <kbd>V</kbd> | Close / float the window |
| <kbd>Super</kbd> <kbd>P</kbd> | Clipboard history |
| <kbd>Super</kbd> <kbd>W</kbd> / <kbd>B</kbd> / <kbd>X</kbd> | Wi-Fi / Bluetooth / power menu |
| <kbd>Super</kbd> <kbd>Esc</kbd> | Lock |
| <kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>S</kbd> | Screenshot a region to the clipboard |

The full list is in [`hyprland.nix`](roles/desktop/home/hyprland.nix).

</details>

## Machines

| Host | What it is | Roles |
|---|---|---|
| `nixos-lt` | Laptop | common, comin, laptop, desktop, gaming, docker, nfsClient, syncthing, impermanent (with root wipe) |
| `nixos-dt` | Desktop | common, comin, desktop, gaming, docker, nfsClient, syncthing, impermanent (with root wipe) |
| `nixos-omen` | HP Omen 15 laptop, LUKS-encrypted | common, comin, laptop, desktop, gaming, docker, nfsClient, syncthing, homeVpn, impermanent (with root wipe) |
| `nixos-vm` | Throwaway VM for testing | common, comin, desktop, nfsClient |
| `nixos-wsl` | WSL distro, stock `nixos` user, no Home Manager | common, comin |

Home Manager also builds standalone for non-NixOS machines:
`home-manager switch --flake .#lucas`.

## Layout

```
flake.nix          inputs + flake-parts with omninix.flakeModules.default
hosts/<name>/      one machine: roles, users, monitors, hardware, disko
roles/             what a machine does (system side, some with a home side)
users/lucas/       who I am: profiles, git/ssh/gpg, personal secrets, pubkeys.nix
profiles/          what a user gets (common, developer, worker)
modules/flake/     flake-parts config: formatter
modules/nixos/     imported into every host (drivers, services)
modules/nixos/internal/  this flake only: identity, site values (site.nix)
modules/home/      imported for every user (zsh, starship, tmux, languages)
modules/home/internal/   this flake only: claude-code
packages/          own packages, available as pkgs.<name> (surfshark, harmony-sase)
overlays/          nixpkgs overrides (overrides.nix)
secrets/           sops files: shared.yaml, <host>.yaml, users/<user>.yaml
wallpapers/        stylix wallpapers
```

Every `.nix` file in these directories is picked up automatically. Adding a role,
profile, package or overlay means adding the file, nothing else. Files under an
`internal/` folder are used here but not exported for other flakes: they read this
flake's inputs or hold values specific to these machines. Third-party modules (disko,
impermanence, stylix, comin, nix-index, nixievim, zen) are listed once in `flake.nix`
as `extraNixosModules` / `extraHomeModules`.

## How it fits together

```mermaid
flowchart LR
  host["🖥️ hosts/nixos-lt"] -->|enables| roles["🧩 roles/<br>desktop, laptop, docker…"]
  host -->|adds| user["👤 users/lucas"]
  user -->|enables| profiles["🎒 profiles/<br>common, developer…"]
  roles -->|system side| nixos["NixOS"]
  roles -->|home side| home["Home Manager"]
  profiles --> home
```

**Hosts pick roles and users:**

```nix
# hosts/nixos-lt/default.nix
{
  roles = {
    common.enable = true;
    laptop.enable = true;
    desktop.enable = true;
    impermanent = {
      enable = true;
      wipe = {
        enable = true;
        acknowledgeDataLoss = true;
      };
    };
  };

  omninix.hostUsers.lucas = {
    enable = true;
    extraGroups = ["wheel" "networkmanager" "docker"];
  };
}
```

**Users pick profiles:**

```nix
# users/lucas/default.nix
{
  profiles = {
    common.enable = true;
    developer.enable = true;
  };
}
```

Each role and profile declares its own `enable` option, so a typo fails the build and
`nix eval .#nixosConfigurations.nixos-dt.config.roles.docker.enable` tells you what's
on.

**Roles with a user side.** `desktop`, `gaming`, `laptop` and `syncthing` ship their Home
Manager half through `home-manager.sharedModules`. Enabling the role on a host gives every
user on it Waybar, Rofi, MangoHud and so on. There's no matching profile to keep in sync.
Hosts set their monitor layout the same way.

### Roles

| Role | What it does |
|---|---|
| `common` | base system: nix settings, SSH, networking, shared secrets |
| `comin` | GitOps: pulls `main` and switches the host; optionally pushes its metrics to Prometheus |
| `desktop` | Hyprland (UWSM), SDDM, Pipewire, Stylix; home side: Waybar, Rofi, Zen, scripts |
| `laptop` | power management; home side: battery alerts |
| `gaming` | Steam, Proton-GE, GameMode; home side: MangoHud, Discord |
| `docker` | Docker daemon, k3d local DNS |
| `nfsClient` | NFS automounts per active user |
| `syncthing` | Syncs home folders through an always-on hub |
| `homeVpn` | WireGuard split tunnel home (NetworkManager profile `home`), started by hand from nm-applet |
| `impermanent` | omninix's shipped role: `/persist` plus a btrfs root wipe on every boot |
| `sops` | omninix's shipped role: secrets from `<host>.yaml` and `shared.yaml` |

### Profiles

| Profile | What it does |
|---|---|
| `common` | everyday tools: nixievim, ghostty, btop, user sops |
| `developer` | git, direnv, Kubernetes tooling, lazygit/lazydocker, claude-code |
| `worker` | work apps (Remmina, Webex, LibreOffice, …) |
| `sops` | omninix's shipped profile: a user's secrets from `users/<user>.yaml` |

## Reuse my roles

The roles, profiles and modules here work in any [omninix](https://github.com/marcolongol/omninix)
flake. They never read this flake's inputs, secrets or personal values; those
live under `internal/` and in `users/lucas`. A piece that needs something you
haven't brought (stylix for the desktop, a server for NFS) says so in an error
when you enable it.

They're opinionated (Hyprland, my keybinds, my tool picks), not personal.

```nix
# your flake.nix
inputs.nix-config = {
  url = "github:marcolongol/nix-config";
  inputs = {
    nixpkgs.follows = "nixpkgs";
    home-manager.follows = "home-manager";
    omninix.follows = "omninix";
  };
};

omninix = {
  # Pick pieces by name; your own roles/, profiles/ and modules win on a clash.
  extraRoles = {inherit (nix-config.roles) common desktop;};
  extraProfiles = {inherit (nix-config.profiles) developer;};
  extraHomeModules = {inherit (nix-config.homeModules) tmux;};
};
```

```nix
# hosts/box/default.nix
{inputs, ...}: {
  imports = [inputs.stylix.nixosModules.stylix];
  roles.common.enable = true;
  roles.desktop.enable = true;
  stylix.image = ./wallpaper.png;
  networking.hostName = "box";
}
```

<details>
<summary><b>What each piece needs from you</b></summary>
<br>

| Piece | You bring |
|---|---|
| `roles.common` | nothing; set your hostname, time zone and any extra ports yourself. comma is on if you import nix-index-database |
| `roles.desktop` | stylix's NixOS module and `stylix.image`. zen is used if you import its HM module, chromium otherwise |
| `roles.nfsClient` | `server` and `shares` |
| `roles.homeVpn` | `address`, `endpoint`, `publicKey`, `allowedIPs`, and a runtime `privateKeyFile`; `dns` is optional |
| `roles.gaming` | nothing (`openFirewall` opens Steam's ports) |
| `roles.docker`, `roles.laptop` | nothing (laptop assumes Intel) |
| `profiles.common` | nothing; nixievim if you import its HM module. Brings zsh, tmux, starship and the Nix tools |
| `profiles.developer` | nothing (it brings its language toolchains) |
| `profiles.worker` | `allowUnfree` |
| `nixosModules.surfshark` | `allowUnfree` (the package itself is included) |
| `nixosModules.cloudflare-tunnel` | `tunnelId`, `domain`, and a runtime `credentialsFile` |
| `homeModules.zsh` | nothing; note that it aliases cat, top, du and ps |
| `homeModules.tmux` | nothing; `weather` and `autoAttach` are optional |

</details>

Not shared, under `internal/`: my identity and keys, site values (hostname,
time zone, deploy, NAS, VPN agents, wallpaper rotation), harmony-sase,
and claude-code.

Pin a revision through your lock. Breaking changes to shared pieces are `!`
commits (`git log --grep '!:'`). Needs omninix with `extraNixosModules`/`internal/`
support (2026-11-03 or later).

## Secrets

sops-nix, using the files in `secrets/`. omninix's shipped `sops` role and profile
pick them up by name; `modules/nixos/internal/secrets.nix` turns the role on and sets
the login password:

| File | Decrypted by | Holds |
|---|---|---|
| `secrets/shared.yaml` | every host (SSH host key, as age) | secrets all hosts need |
| `secrets/<host>.yaml` | that host | the host's own secrets (its default sops file) |
| `secrets/users/lucas.yaml` | every host, and me (YubiKey GPG) | my login password (`hashed-password`), plus Home Manager secrets |

Who can decrypt what is in [`.sops.yaml`](.sops.yaml). Home Manager secrets decrypt
at login through the YubiKey. Without the key plugged in they stay empty until
`systemctl --user start sops-nix.service`.

Login also accepts the YubiKey's SSH key through `pam_ssh_agent_auth`
(`modules/nixos/internal/identity.nix`); the password is the fallback. Users are immutable
(`users.mutableUsers = false`) on every host with repo users.

## Impermanence

`nixos-lt`, `nixos-dt` and `nixos-omen` throw away their root on every boot. Only what's in
`/persist` survives. Anything that needs to stick is declared next to the config that
uses it:

```nix
omninix.persistence.directories = [".config/remmina"]; # in a user or profile
omninix.persistence.directories = ["/var/lib/docker"]; # in a host or role
```

How the wipe works, its safety checks, and live-USB recovery:
[omninix docs/impermanence.md](https://github.com/marcolongol/omninix/blob/main/docs/impermanence.md).

## Adding a machine

> [!WARNING]
> Enabling the wipe before the host key is in `/persist` locks you out: sops can't
> decrypt the password.

<details>
<summary><b>Show the five steps</b></summary>
<br>

1. **Host config.** Create `hosts/<name>/default.nix` plus `disko-config.nix`,
   copying from `nixos-lt`. Start **without** `impermanent.wipe`.
2. **Secrets.** Add a placeholder age key and a `creation_rules` entry for the host in
   `.sops.yaml`, then create `secrets/<name>.yaml` with `sops`. Commit and push so
   comin can pull on first boot.
3. **Install** from a NixOS ISO:
   ```bash
   sudo disko --mode disko hosts/<name>/disko-config.nix
   sudo nixos-generate-config --no-filesystems --root /mnt
   cp /mnt/etc/nixos/hardware-configuration.nix hosts/<name>/hardware-config.nix
   sudo nixos-install --flake .#<name>
   ```
4. **Real host key.** On the new host run `ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub`.
   Then, on a machine with the YubiKey:
   - put that key in `.sops.yaml` in place of the placeholder;
   - run `sops updatekeys` on `shared.yaml`, `<name>.yaml` and `users/lucas.yaml`;
   - commit and push.
5. **Then the wipe.** Copy the SSH host keys and `/etc/machine-id` into `/persist`,
   reboot once to check, then enable `impermanent.wipe`. Follow the
   [staged rollout](https://github.com/marcolongol/omninix/blob/main/docs/impermanence.md#%EF%B8%8F-rolling-it-out-on-an-existing-machine).

</details>

## Day to day

```bash
nh os switch .                  # apply locally
nix flake check                 # what CI runs, plus `nix fmt -- --check .`
nix fmt                         # alejandra
nixos-rebuild build-vm --flake .#nixos-vm
```

- **Deploys:** comin on each host pulls `main` and switches by itself.
- **Updates:** Renovate opens PRs for flake inputs and the k3d cluster image; nothing automerges, every
  bump is reviewed.
- **CI:** on PRs and pushes to `main`: checks the flake and formatting,
  evaluates the standalone Home Manager config, and builds the WSL tarball.
