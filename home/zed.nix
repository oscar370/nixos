{ lib, pkgs, ... }:
let
  # WORKAROUND(https://github.com/zed-industries/gpui/issues/169): with
  # client-side decorations the restored window width shrinks by 20px on
  # every restart. Force server-side decorations via XWayland; remove once
  # the issue is fixed (and use the default package)
  zed-editor = pkgs.symlinkJoin {
    inherit (pkgs.zed-editor)
      pname
      version
      meta
      passthru
      ;
    paths = [ pkgs.zed-editor ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/zeditor \
        --set ZED_WINDOW_DECORATIONS server \
        --set WAYLAND_DISPLAY ""
    '';
  };
in
{
  # Found through PATH by the LSP settings below (binary.path_lookup)
  home.packages = with pkgs; [
    nixd
    nixfmt
  ];

  programs.zed-editor = {
    enable = true;
    package = zed-editor;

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
}
