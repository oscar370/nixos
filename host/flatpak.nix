{
  config,
  ...
}:
{
  services.flatpak = {
    enable = true;

    packages = [
      # Apps
      "md.obsidian.Obsidian"
      "org.mozilla.firefox"
      "io.missioncenter.MissionCenter"
      "io.github.CyberTimon.RapidRAW"
      "com.spotify.Client"
      "io.github.kolunmi.Bazaar"

      # Development
      "dev.zed.Zed"

      # Gaming
      "com.valvesoftware.Steam"
      "com.valvesoftware.Steam.CompatibilityTool.Proton-GE"
    ];

    update = {
      onActivation = true;
      auto = {
        enable = true;
        onCalendar = "weekly";
      };
    };

    overrides.settings = {
      global = {
        Environment = {
          # The sandbox can't read NixOS's /etc/localtime symlink
          TZ = config.time.timeZone;
          XCURSOR_PATH = "/run/host/user-share/icons:/run/host/share/icons";

          # Input method (GNOME uses IBus)
          GTK_IM_MODULE = "ibus";
          QT_IM_MODULE = "ibus";
          XMODIFIERS = "@im=ibus";
        };

        Context.filesystems = [
          # Cursor and icon themes are symlinks into the Nix store
          "/nix/store:ro"
          "xdg-data/icons:ro"

          # GTK theme settings
          "xdg-config/gtk-3.0:ro"
          "xdg-config/gtk-4.0:ro"

          # External drives
          "/mnt"
          "/media"
          "/run/media"
        ];
      };

      "dev.zed.Zed" = {
        Environment = {
          ZED_FLATPAK_NO_ESCAPE = "1";

          # WORKAROUND(https://github.com/zed-industries/gpui/issues/169):
          # Zed subtracts the CSD inset from the restored width on every
          # restart. Server-side decorations avoid the bug, but GNOME Wayland
          # doesn't support them, so force XWayland (via "!wayland" below).
          ZED_WINDOW_DECORATIONS = "server";
        };

        Context = {
          filesystems = [
            "host"
            "xdg-config/git:ro"
            "home/.gitconfig:ro"
            "xdg-config/gh"
            "~/.ssh:ro"
          ];

          # "!wayland" forces XWayland; GNOME Wayland doesn't support
          # server-side decorations (see ZED_WINDOW_DECORATIONS above).
          sockets = [
            "ssh-auth"
            "x11"
            "!wayland"
          ];

          # See ZED_WINDOW_DECORATIONS above
          shared = [
            "ipc"
          ];
        };

        "Session Bus Policy" = {
          "org.freedesktop.Flatpak" = "talk";
          "org.freedesktop.secrets" = "talk";
        };
      };
    };
  };

  # udev rules for Steam controllers and VR (programs.steam used to enable these)
  hardware.steam-hardware.enable = true;

  # Lets Flatpaks see the system fonts
  fonts.fontDir.enable = true;
}
