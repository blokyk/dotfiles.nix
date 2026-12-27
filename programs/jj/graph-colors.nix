# jj allows coloring parallel graph lines (generally occurring because of branches)
# in the log, just like `git log --graph` does, but you need to configure it manually,
# and it doesn't tile to higher numbers; therefore, we need to set a high number of
# them directly

# fixme: for some reason this doesn't actually apply above 12???

{ lib, ... }: {
  programs.jujutsu = {
    settings.colors =
      let
        maxBranches = 50;
        colors = [
          "default"
          "green"
          "yellow"
          "blue"
          "magenta"
          "cyan"
          "red"
        ];
        colorCount = lib.length colors;

        xs = lib.range 0 maxBranches;

        # since `mod` is not a builtin, it is incredibly slow,
        # so instead of relying on that to fake an infinitely-repeating
        # `colors` list, we actually duplicate `colors` until we have
        # enough
        infiniteScheme = lib.concatLists (
          lib.replicate
            (lib.ceil (maxBranches / (colorCount + 0.0))) # i + 0.0 turns it into a float
            colors
        );

        lines = lib.genAttrs' xs (i: {
          name = "graph line${toString i}";
          value = lib.elemAt infiniteScheme i;
        });

        # by default, coloring graph lines also recolors the nodes,
        # so reset them to default colors (which will be modified by
        # log_node labels if needed)
        nodes = lib.genAttrs' xs (i: {
          name = "graph line${toString i} node";
          value = "default";
        });
      in lines // nodes;
  };
}
