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

  # Language servers are not installed here: each project's devenv provides
  # them and Zed finds them in the project's PATH instead of downloading its
  # own copy (which, if native, wouldn't even run on NixOS)
  pathLookup = {
    binary.path_lookup = true;
  };

  # For servers that ignore path_lookup and always download, give the binary
  # explicitly; a bare name is still resolved in the project's PATH
  binary = path: arguments: {
    binary = { inherit path arguments; };
  };
in
{
  # Global: used outside devenv projects (this repo, loose scripts)
  home.packages = with pkgs; [
    nixd
    nixfmt

    bash-language-server
    shellcheck
    shfmt
  ];

  programs.zed-editor = {
    enable = true;
    package = zed-editor;

    extensions = [
      "vscode-dark-modern"
      "material-icon-theme"
      "nix"
      "html"
      "svelte"
      "csharp"
      "blueprint"
      "meson"
      "git-firefly"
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

      # Use Nix's Node instead of downloading one
      # (https://github.com/zed-industries/zed/issues/12589). The warning shows
      # up once Zed supports experimental.permissions; then uncomment it below
      # and remove the warnIf
      node =
        lib.warnIf (lib.versionAtLeast pkgs.zed-editor.version "1.33.0")
          "Zed ${pkgs.zed-editor.version} supports experimental.permissions; uncomment it in home/zed.nix"
          {
            path = lib.getExe pkgs.nodejs;
            npm_path = lib.getExe' pkgs.nodejs "npm";
          };

      # Ask before Zed manages npm or runs npm commands
      # experimental.permissions = {
      #   management = "ask";
      #   default = "prompt";
      # };

      lsp =
        lib.genAttrs [
          "bash-language-server"
          "vtsls" # TS/JS, React and GJS
          "tailwindcss-language-server"
          "vscode-html-language-server"
          "vscode-css-language-server"
          "json-language-server"
          "rust-analyzer"
          "basedpyright"
          "ruff"
          "mesonlsp"
        ] (_: pathLookup)
        // {
          nixd = pathLookup // {
            initialization_options.formatting.command = [ "nixfmt" ];
          };

          blueprint = lib.recursiveUpdate pathLookup {
            binary.arguments = [ "lsp" ];
          };

          eslint = binary "vscode-eslint-language-server" [ "--stdio" ];
          svelte-language-server = binary "svelteserver" [ "--stdio" ];
          roslyn = binary "roslyn-language-server" [
            "--stdio"
            "--autoLoadProjects"
          ];
        };

      languages = {
        Nix = {
          language_servers = [ "nixd" ];
          formatter = "language_server";
        };

        # Only Roslyn; the extension would download the other C# servers
        CSharp.language_servers = [
          "roslyn"
          "!omnisharp"
          "!csharp-ls"
        ];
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
