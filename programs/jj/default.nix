{ ... }: {
  imports = [
    ./graph-colors.nix
    ./jj-check.nix
  ];

  programs.jujutsu = {
    enable = true;

    settings = {
      user = {
        name = "blokyk";
        email = "courvoisier.zoe@gmail.com";
      };

      # ui.diff-formatter = ":git";
      ui.diff-formatter = ["delta" "--width=185" "$left" "$right"];

      git.private-commits = "private()";

      revset-aliases = {
        # never push commits that start with `private:` or `wip:`,
        # or that don't have a description at all
        "private()" = ''
          description("private:*") | wip()
        '';
        "wip()" = ''
          description("wip:*") | description("")

        '';
      };

      aliases = {
        # git-like aliases
        blame = ["file" "annotate"];
        cat = ["file" "show"];
      };
    };
  };
}
