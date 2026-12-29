{ pkgs, lib, ... }: {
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

      colors = {
        "node elided" = "default";
        "node empty" = "default";
      };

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

      template-aliases = {
        # trick to allow comments in templates :p
        "comment(txt)" = "";

        # only print username instead of email
        "format_short_signature(signature)" = "coalesce(signature.name(), signature.email().local())";
        # print rev's creation timestamp, not change timestamp
        "commit_timestamp(commit)" = "commit.author().timestamp()";
        # print dates as relative if less than a week ago
        "format_timestamp(timestamp)" = ''
            if(timestamp.after("1 week ago"),
                timestamp.ago(),
                timestamp.format("%Y-%m-%d"),
            )
        '';
        # if the description is empty, display its diff summary instead
        "format_commit_description_summary(commit)" = ''
          coalesce(
            description.first_line(),
            label(
              "description placeholder",
              comment("for some reason, TreeDiff.summary() has a trailing newline, so remove it") ++
              replace(regex:"\n$", diff.summary(), |_| "")
            )
          )
        '';
      };

      templates = {
        log_node = ''
          comment("using coalesce() means these are in highest-to-lowest priority") ++
          coalesce(
            if(!self, label("elided", "·")),
            if(root, label("root", "┴")),

            if(current_working_copy, label("working_copy", "@")),
            if(immutable, label("immutable", "◆")),

            if(conflict, label("conflict", "×")),
            if(divergent, label("divergent", "Y")),

            comment("avoid using revsets for performance reasons"),
            if(description.starts_with("wip:"), label("wip", "?")),
            if(description.starts_with("private:"), label("private", "◇")),

            if(empty, label("empty", "○")),
            "●"
         )
        '';
      };

      aliases = {
        # git-like aliases
        blame = ["file" "annotate"];
        cat = ["file" "show"];

        # shortcuts
        a = ["absorb"];
        ed = ["edit"];
        sq = ["squash"];
        rb = ["rebase"];
        sh = ["show"];
      };
    };
  };
}
