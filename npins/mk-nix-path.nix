# uses the info from the npins `sources.json` to create a NIX_PATH
# value that will use the pinned versions
#
# for example:
#   $ nix eval --raw -f mk-nix-path.nix
#   nixpkgs=/nix/store/...-source:home-manager=/nix/store/...-source
{ pins ? import ./default.nix {} }:
let
  inherit (builtins) attrValues concatStringsSep mapAttrs storePath substring;

  mkStorePath = pin:
    let path = pin.outPath or pin; in
    if substring 0 11 (toString path) == "/nix/store/" then
      storePath path
    else
      "${path}";

  namedPaths = attrValues (
    mapAttrs
      (name: pin: "${name}=${mkStorePath pin}")
      pins
  );
in
  concatStringsSep ":" namedPaths
