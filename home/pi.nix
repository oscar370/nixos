{ config, pkgs, ... }:
{
  programs.pi-coding-agent = {
    enable = true;

    configDir = "${config.xdg.configHome}/pi/agent";

    extraPackages = with pkgs; [
      nodejs
      bun
    ];

    settings = {
      packages = [
        "npm:pi-claude-subscription"
      ];
    };
  };
}
