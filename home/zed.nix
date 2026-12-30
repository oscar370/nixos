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
  home.packages = with pkgs; [
    nixd
    nixfmt

    package-version-server
  ];

  programs.zed-editor = {
    enable = true;
    package = zed-editor;

    extensions = [
      "astro"
      "blueprint"
      "csharp"
      "emmet"
      "git-firefly"
      "html"
      "material-icon-theme"
      "meson"
      "nix"
      "svelte"
      "toml"
      "vscode-dark-modern"
    ];

    userSettings = {
      disable_ai = true;
      auto_update = false;
      base_keymap = "VSCode";
      load_direnv = "direct";
      format_on_save = "on";
      session.trust_all_worktrees = true;

      ui_font_size = 16;
      buffer_font_size = 15;
      soft_wrap = "editor_width";
      icon_theme = "Material Icon Theme";
      theme = {
        mode = "dark";
        light = "One Light";
        dark = "VSCode Dark Modern";
      };

      outline_panel.dock = "left";
      collaboration_panel.dock = "left";
      git_panel.dock = "left";
      project_panel.dock = "left";

      node = {
        path = lib.getExe pkgs.nodejs;
        npm_path = lib.getExe' pkgs.nodejs "npm";
      };

      lsp = {
        nixd = {
          initialization_options.formatting.command = [
            "nixfmt"
          ];
        };
      };

      languages = {
        Nix = {
          language_servers = [ "nixd" ];
          formatter = "language_server";
        };
        TypeScript.code_actions_on_format."source.organizeImports" = true;
        Svelte.code_actions_on_format."source.organizeImports" = true;
      };
    };
  };
}
