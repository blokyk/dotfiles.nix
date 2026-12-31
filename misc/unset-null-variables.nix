# a tiny module to ensure sessionVariables that are set to null are *explicitely* unset
# (by defaulting they're treated as just not touched by HM, but this sucks if you ask me)
{ config, lib, ... }: {
  home.sessionVariablesExtra =
    let
      nullVars = lib.attrNames (
        lib.filterAttrs (_: val: val == null) config.home.sessionVariables
      );
    in
      lib.concatMapStringsSep "\n" (name: "unset ${name}") nullVars;
}
