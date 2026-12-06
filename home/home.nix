{
  pkgs,
  lib,
  ...
}:
{
  imports = [ ./xdg.nix ];

  home = {
    packages = with pkgs; [
      nixd
      nixfmt
      devenv
      xdg-ninja
      vscodium

      obsidian
      spotifast
      rapidraw
      mission-center
      firefox
      distrobox
    ];
  };

  programs = {
    bash = {
      enable = true;
      initExtra = ''
        eval "$(${lib.getExe pkgs.devenv} hook bash)"
      '';
    };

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

  services = {
    syncthing.enable = true;
  };

  home.stateVersion = "26.05";
}
