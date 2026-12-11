{ pkgs, ... }:

{
  home.packages = with pkgs; [
    zathura
  ];

  harmonix.configLinks."zathura" = "zathura";

  # zathura has no sort option of its own: its file chooser is GTK's, reached
  # through xdg-desktop-portal-gtk (GTK3) or, without a portal, its own GTK4
  # dialog, and both read their order from these dconf keys. They are shared
  # by every GTK file picker, not just zathura's. Like any dconf seed, a
  # rebuild resets whatever order was last picked in the dialog.
  dconf.settings =
    let
      newestFirst = {
        sort-column = "modified";
        sort-order = "descending";
      };
    in
    {
      "org/gtk/settings/file-chooser" = newestFirst;
      "org/gtk/gtk4/settings/file-chooser" = newestFirst;
    };
}
