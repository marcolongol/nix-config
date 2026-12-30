# omninix imports overlays without `inputs`, so take the locked claude-code-manifest input from flake.lock.
_final: prev: let
  lock = builtins.fromJSON (builtins.readFile ../flake.lock);
  manifest = lock.nodes.${lock.nodes.root.inputs.claude-code-manifest}.locked;
in {
  claude-code = prev.claude-code.override {
    manifest = prev.lib.importJSON (fetchTree manifest);
  };
}
