{
  pkgs,
  lib,
  ...
}:
{
  imports = [ ./xdg.nix ];

  home.packages = with pkgs; [
    nixd
    nixfmt
    devenv
    xdg-ninja

    firefox
    mission-center
    obsidian
    rapidraw
    spotifast
    zed-editor
  ];

  programs = {
    bash = {
      enable = true;
      initExtra = ''
        eval "$(${lib.getExe pkgs.devenv} hook bash)"
      '';
    };

    distrobox.enable = true;

    git = {
      enable = true;
      settings.user = {
        name = "oscar370";
        email = "57201580+oscar370@users.noreply.github.com";
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
    };
  };

  services.syncthing.enable = true;

  home.stateVersion = "26.05";
}
