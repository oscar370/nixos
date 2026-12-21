{ pkgs, ... }:
{
  imports = [
    ./xdg.nix
    ./shell.nix
    ./git.nix
    ./zed.nix
    ./pi.nix
  ];

  # Programs without settings; once one needs configuration, move it to its
  # own module along with its dependencies
  home.packages = with pkgs; [
    xdg-ninja

    firefox
    mission-center
    obsidian
    rapidraw
    spotifast
  ];

  services.syncthing.enable = true;

  home.stateVersion = "26.05";
}
