{ lib, pkgs, ... }:
let
  cursor = {
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
  };

  # "media toggle" -> [ "noctalia" "msg" "media" "toggle" ]
  noctalia = command: lib.splitString " " "noctalia msg ${command}";
in
{
  home = {
    packages = with pkgs; [
      file-roller
      unrar
    ];

    pointerCursor = cursor // {
      enable = true;
      dotIcons.enable = false;
    };
  };

  wayland.windowManager.niri = {
    enable = true;
    # The NixOS module already provides both
    systemd.enable = false;
    portalPackage = null;

    enableDefaultConfig = true;

    settings = {
      input.mouse.accel-profile = "flat";

      cursor = {
        xcursor-theme = cursor.name;
        xcursor-size = cursor.size;
      };

      prefer-no-csd = { };
      hotkey-overlay.skip-at-startup = { };

      # Lets Noctalia's notifications focus windows
      debug.honor-xdg-activation-with-invalid-serial = { };

      binds = {
        "Mod+Q".close-window = { };
        "Mod+E".spawn = [ "nautilus" ];
        "Mod+T".spawn = [ "kgx" ];

        "Mod+Space".spawn = noctalia "panel-toggle launcher";
        "Mod+D".spawn = noctalia "panel-toggle launcher";
        "Super+Alt+L".spawn = noctalia "session lock";
        "XF86AudioPlay".spawn = noctalia "media toggle";
        "XF86AudioNext".spawn = noctalia "media next";
        "XF86AudioPrev".spawn = noctalia "media previous";

        "Mod+Shift+S".spawn = noctalia "screenshot-region";
        "Print".spawn = noctalia "screenshot-region";
        "Ctrl+Print".spawn = noctalia "screenshot-fullscreen";
        "Alt+Print".screenshot-window._props.write-to-disk = false;

        "Mod+Plus".set-column-width = "+10%";
        "Mod+F1".show-hotkey-overlay = { };
      };

      _children = [
        {
          output = {
            _args = [ "HDMI-A-1" ];
            mode = "1920x1080";
          };
        }
        {
          window-rule._children = [
            { match._props.app-id = "dev.noctalia.Noctalia"; }
            { open-floating = true; }
          ];
        }
        {
          window-rule._children = [
            { geometry-corner-radius = 12; }
            { clip-to-geometry = true; }
          ];
        }
      ];
    };
  };

  programs.noctalia = {
    enable = true;
    systemd.enable = true;

    settings = {
      shell = {
        polkit_agent = true;
        launch_apps_as_systemd_services = true;
      };

      theme = {
        mode = "dark";
        source = "wallpaper";
      };

      osd.kinds = {
        lock_keys = false;
        media = false;
      };

      bar.default = {
        margin_ends = 0;
        radius_top_left = 0;
        radius_top_right = 0;
      };
    };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      lib.genAttrs [
        "image/avif"
        "image/bmp"
        "image/gif"
        "image/heic"
        "image/jpeg"
        "image/jxl"
        "image/png"
        "image/svg+xml"
        "image/tiff"
        "image/webp"
      ] (_: "org.gnome.Loupe.desktop")
      // lib.genAttrs [
        "video/mp4"
        "video/mpeg"
        "video/quicktime"
        "video/webm"
        "video/x-matroska"
        "video/x-msvideo"
      ] (_: "org.gnome.Showtime.desktop")
      // {
        "inode/directory" = "org.gnome.Nautilus.desktop";
        "application/pdf" = "org.gnome.Papers.desktop";
        "text/plain" = "org.gnome.TextEditor.desktop";
        "application/vnd.rar" = "org.gnome.FileRoller.desktop";
        "application/x-rar" = "org.gnome.FileRoller.desktop";
      };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    icon-theme = "Adwaita";
  };
}
