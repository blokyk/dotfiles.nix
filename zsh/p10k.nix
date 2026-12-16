{ config, lib, ... }: {
  programs.zsh-powerlevel10k = {
    enable = true;
    theme = lib.mkMerge [
      config.programs.zsh-powerlevel10k.themes.robbyrussell
      {
        mode = "compatible";

        left-prompt = lib.mkAfter [ "jj" ];

        prompt-char.symbol = lib.mkForce "\${\${NIX_SHELL_LEVEL:+%Bλ%b}:-%B➜%b }";

        # this is the default robbyrussell git indicator, but with an
        # added pink '*' before the status if there are any changes
        # in the stash
        vcs.formatter = lib.mkOrder 1300 ''
          # if there are things in the stash, add a pink star before the status
          if (( VCS_STATUS_STASHES > 0 )); then
            my_git_format+="''${1+%13F}*"
          fi
        '';

        jj = {
          workflow = "squash";

          enabledAtoms = [
            "pre"
            "change"
            " "
            "|"
            " "
            "desc"
            "post"
          ];

          atoms = {
            pre.content = ''res+="%B%F{blue}jj:("'';
            post.content = ''res+="%B%F{blue})"'';

            "|".content = ''res+="%F{244}|%f"'';

            change.showCommitID = false;
            desc = {
              emptyIcon = "✏️ "; # this is actually emoji+nbsp, because on tilix the emoji isn't large enough
              maxLength = 25;
            };
          };
        };
      }
    ];
  };
}
