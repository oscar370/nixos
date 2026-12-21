{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.devenv ];

  programs = {
    bash = {
      enable = true;
      initExtra = ''
        eval "$(${lib.getExe pkgs.devenv} hook bash)"
      '';
    };

    distrobox.enable = true;
  };
}
