{ ... }:

{
  imports = [
    # Shared option plumbing used by the app modules below.
    ../../modules/home/config-links.nix
    ../../modules/home/home-layout

    ../../modules/home/ssh
    ../../modules/home/neovim
    ../../modules/home/notes
    ../../modules/home/firefox
    ../../modules/home/gtk
    ../../modules/home/starship
    ../../modules/home/vscode
    ../../modules/home/hyprland
    ../../modules/home/quickshell
    ../../modules/home/kitty
    ../../modules/home/yazi
    ../../modules/home/matugen
    ../../modules/home/swaync
    ../../modules/home/fastfetch
    ../../modules/home/zathura
    ../../modules/home/calcure
    ../../modules/home/cursor
    ../../modules/home/stremio
    ../../modules/home/spotify
    ../../modules/home/pinta
    ../../modules/home/gnome-calculator
    ../../modules/home/qbittorrent
    ../../modules/home/snapshot
  ];

  services.playerctld.enable = true;

  home.stateVersion = "26.11";
}
