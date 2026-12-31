{ config, lib, pkgs, ... }: {
  nixpkgs.overlays = [(final: prev: {
    whitesur-gtk-theme = prev.whitesur-gtk-theme.overrideAttrs (prev: {
      # for some reason, gtk-4.0 doesn't load gtk.gresource when reading CSS files,
      # therefore we need to extract them ourselves
      postInstall = (prev.postInstall or "") + ''
        for rsrc in "$out"/share/themes/*/gtk-4.0/gtk.gresource; do
          gtk_css="$(dirname "$rsrc")/gtk.css"
          gtk_dark_css="$(dirname "$rsrc")/gtk-dark.css"

          rm "$gtk_css" "$gtk_dark_css" # delete the links (to avoid writing to the original files)

          gresource extract "$rsrc" /org/gnome/theme/gtk.css > "$gtk_css"
          gresource extract "$rsrc" /org/gnome/theme/gtk-dark.css > "$gtk_dark_css"
        done
      '';
    });
  })];

  programs.gnome-shell.theme = {
    name = "WhiteSur-Dark";
    package = pkgs.whitesur-gtk-theme;
  };

  gtk.enable = true;
  gtk.gtk3.enable = true;
  gtk.gtk4.enable = true;

  home.sessionVariables."GTK_THEME" = config.gtk.theme.name;
  gtk.gtk3.theme = config.gtk.theme;
  gtk.gtk4.theme = config.gtk.theme;
  gtk.theme = {
    name = "WhiteSur-Dark";
    package = pkgs.whitesur-gtk-theme;
  };

  # fix *baffling* bug where gtk fails to completely read the theme if it's `@include`d,
  # instead erroring with `gtk_css_section_get_bytes: assertion 'section != NULL' failed`
  xdg.configFile."gtk-4.0/gtk.css".source =
    let cfg = config.gtk.gtk4; in
    lib.mkIf cfg.enable "${cfg.theme.package}/share/themes/${cfg.theme.name}/gtk-4.0/gtk.css";

  gtk.iconTheme = {
    name = "WhiteSur-dark";
    package = pkgs.whitesur-icon-theme;
  };

  # gtk.cursorTheme = {
  #   name = "capitaine-cursors-lo";
  #   package = pkgs.capitaine-cursors;
  # };

  # home.pointerCursor = {
  #   enable = true;
  #   name = "capitaine-cursors-lo";
  #   package = pkgs.capitaine-cursors;
  # };
}
