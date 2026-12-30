# flake-parts config beyond the omninix wiring in flake.nix.
{lib, ...}: {
  perSystem = {pkgs, ...}: let
    # grep fails the build when no files match; deadnix alone would pass.
    lint = ext: command:
      pkgs.runCommand "lint-${ext}" {
        src = lib.fileset.toSource {
          root = ../..;
          fileset = lib.fileset.fileFilter (file: file.hasExt ext) ../..;
        };
      } ''
        find "$src" -type f -print0 | grep -z . | xargs -0 -t ${command}
        touch "$out"
      '';
  in {
    formatter = pkgs.alejandra;
    # Overlays aren't exported as packages; this makes `nix profile install .#claude-code` work.
    packages.claude-code = pkgs.claude-code;
    checks = {
      shellcheck = lint "sh" (lib.getExe pkgs.shellcheck);
      deadnix = lint "nix" "${lib.getExe pkgs.deadnix} --fail";
    };
  };
}
