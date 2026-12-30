# flake-parts config beyond the omninix wiring in flake.nix.
{lib, ...}: {
  perSystem = {pkgs, ...}: {
    formatter = pkgs.alejandra;
    # Overlays aren't exported as packages; this makes `nix profile install .#claude-code` work.
    packages.claude-code = pkgs.claude-code;
    # GNU xargs runs shellcheck even without input, so finding no scripts fails.
    checks.shellcheck =
      pkgs.runCommand "shellcheck" {
        src = lib.fileset.toSource {
          root = ../..;
          fileset = lib.fileset.fileFilter (file: file.hasExt "sh") ../..;
        };
        nativeBuildInputs = [pkgs.shellcheck];
      } ''
        find "$src" -name '*.sh' -print0 | xargs -0 -t shellcheck
        touch "$out"
      '';
  };
}
