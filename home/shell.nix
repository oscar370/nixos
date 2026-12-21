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

    direnv = {
      enable = true;
      enableBashIntegration = false;
      stdlib = ''
        eval "$(${lib.getExe pkgs.devenv} direnvrc)"
      '';
    };

    distrobox.enable = true;
  };
}
