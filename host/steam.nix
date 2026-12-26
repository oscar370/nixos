{
  config,
  username,
  pkgs,
  ...
}:
let
  inherit (config.home-manager.users.${username}.xdg) dataHome;
  steamHome = "${dataHome}/steam-home";
in
{
  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraEnv.HOME = steamHome;
    };
  };
}
