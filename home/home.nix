{
  pkgs,
  lib,
  config,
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

    zed-editor = {
      enable = true;

      # Workaround zed-industries/gpui#169: con CSD el ancho se reduce 20px en cada reinicio.
      package = pkgs.symlinkJoin {
        inherit (pkgs.zed-editor) pname version meta passthru;
        paths = [ pkgs.zed-editor ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/zeditor \
            --set ZED_WINDOW_DECORATIONS server \
            --set WAYLAND_DISPLAY ""
        '';
      };

      extensions = [
        "vscode-dark-modern"
        "material-icon-theme"
        "nix"
      ];

      userSettings = {
        theme = {
          mode = "dark";
          dark = "VSCode Dark Modern";
          light = "One Light";
        };
        icon_theme = "Material Icon Theme";

        session.trust_all_worktrees = true;

        disable_ai = true;
        format_on_save = "on";

        lsp = {
          nixd = {
            binary.path_lookup = true;
            initialization_options.formatting.command = [ "nixfmt" ];
          };

          blueprint.binary = {
            path_lookup = true;
            arguments = [ "lsp" ];
          };
        };

        languages = {
          Nix = {
            language_servers = [ "nixd" ];
            formatter = "language_server";
          };
        }
        // lib.genAttrs [ "TypeScript" "Svelte" ] (_: {
          code_actions_on_format."source.organizeImports" = true;
        });
      }
      //
        lib.genAttrs
          [
            "project_panel"
            "outline_panel"
            "git_panel"
            "collaboration_panel"
          ]
          (_: {
            dock = "left";
          });
    };

    pi-coding-agent = {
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
  };

  services.syncthing.enable = true;

  home.stateVersion = "26.05";
}
