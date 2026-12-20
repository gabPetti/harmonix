{ pkgs, ... }:

{
  # Install Yazi and CLI preview tools
  home.packages = with pkgs; [
    yazi # The file manager
    ffmpegthumbnailer # Video thumbnail generation
    p7zip # Archive previews (.zip, .7z, etc.)
    jq # JSON previewing
    # PDF previewing runs `pdftoppm`, which is in poppler-utils; plain
    # `poppler` is only the library and clashes with it on libpoppler.so.
    poppler-utils
    fd # Fast file searching
    ripgrep # Fast content searching
    fzf # Fuzzy filtering
    zoxide # Smart directory jump integration
  ];

  harmonix.configLinks."yazi" = "yazi";
}
