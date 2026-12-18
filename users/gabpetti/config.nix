{ config, lib, pkgs, vars, ... }:

let
  virt = config.harmonix.virtualisation;
in
{
  users.users.${vars.username} = {
    isNormalUser = true;
    description = vars.fullName;

    # The docker/libvirtd groups only exist when their daemon is enabled, so
    # they follow the toggles in modules/core/virtualization.nix rather than
    # being listed unconditionally.
    extraGroups = [ "networkmanager" "wheel" "input" ]
      ++ lib.optional virt.docker.enable "docker"
      ++ lib.optional virt.libvirtd.enable "libvirtd";

    shell = pkgs.zsh;
    packages = with pkgs; [
      vim
      zip
      unzip
      psmisc
      discord-ptb
      heroic
      gh
      nodejs
      # Libraries must be baked into the interpreter: listed as separate
      # packages they land on PATH but not on python3's import path.
      (python3.withPackages (ps: [ ps.pip ps.holidays ps.requests ps.pwntools ]))
      jdk
      maven
      libnotify
      btop
      perl
      steam-run
      claude-code
      antigravity-cli
      thunar
    ];
  };
}
