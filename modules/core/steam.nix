{ ... }:

{
  # Steam has to be a NixOS program rather than a plain package: the module also
  # turns on 32-bit graphics drivers and the udev rules controllers need.
  programs.steam.enable = true;
}
