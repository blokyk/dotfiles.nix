{ config, lib, pkgs, ... }:
let
  firefox = config.programs.firefox.package;
in {
  # favorite apps don't have a standard way to be set
  dconf.settings = {
    "org/gnome/shell" = {
      favorite-apps = [
        "org.gnome.Nautilus.desktop"
        "${lib.getName firefox.desktopItem}"
        "com.gexperts.Tilix.desktop"
      ];
    };
  };

  xdg.mime.enable = true;

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "application/zip" = "org.gnome.FileRoller.desktop";
      "application/vnd.rar" = "org.gnome.FileRoller.desktop";
      "application/x-compressed-tar" = "org.gnome.FileRoller.desktop";

      "text/markdown" = "org.gnome.TextEditor.desktop";

      # open binary files in imhex by default
      "application/octet-stream" = "imhex.desktop";

      "video/*" = "vlc.desktop";
    };

    # everything in defaultApplications *needs* to have an explicit association,
    # so just add it by default in case it's not set already
    associations.added = config.xdg.mimeApps.defaultApplications;
  };

  xdg.desktopEntries = {
    xcolor = {
      name = "XColor";
      genericName = "Color picker";
      comment = "Pick a color from any app on screen";
      icon = "xcolor"; # already in the theme, so no need for an actual icon :)
      categories = [
        "Utility"
        "ImageProcessing"
      ];

      exec = "bash -c \"sleep 1; ${lib.getExe pkgs.xcolor} --selection clipboard\"";
      terminal = false;

      actions = {
        "rgb" = {
          name = "Pick in RGB";
          exec = "bash -c \"sleep 1; ${lib.getExe pkgs.xcolor} --selection clipboard --format rgb\"";
        };
      };
    };
  };
}
