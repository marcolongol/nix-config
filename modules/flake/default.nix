# flake-parts config beyond the omninix wiring in flake.nix.
{
  perSystem = {pkgs, ...}: {
    formatter = pkgs.alejandra;
    # Overlays aren't exported as packages; this makes `nix profile install .#claude-code` work.
    packages.claude-code = pkgs.claude-code;
  };
}
