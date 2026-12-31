{ pkgs, ... }:
{
  imports = [
    ./xdg.nix
    ./shell.nix
    ./git.nix
    ./zed.nix
    ./gamepad-launcher.nix
  ];

  home.packages = with pkgs; [
    xdg-ninja

    firefox
    mission-center
    obsidian
    rapidraw
    spotifast
    heroic
  ];

  services = {
    syncthing.enable = true;
    easyeffects.enable = true;
  };

  home.stateVersion = "26.05";
}
