{ ... }: {
  imports = [ ./jj-check.nix ];

  programs.jujutsu = {
    enable = true;

    settings = {
      user = {
        name = "blokyk";
        email = "courvoisier.zoe@gmail.com";
      };

      ui.diff-formatter = ":git";

      revset-aliases = {
        # never push commits that start with `private:` or `wip:`,
        # or that don't have a description at all
        "private()" = ''
          description("private:*") | description("wip:*") | description("")
        '';
      };

      git.private-commits = "private()";
    };
  };
}
