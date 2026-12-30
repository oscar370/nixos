{
  config,
  pkgs,
  username,
  ...
}:
{
  home-manager.users.${username}.imports = [ ./home.nix ];

  programs = {
    niri.enable = true;

    noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };

    gnome-disks.enable = true;

    # Shell integration for GNOME Console
    bash.vteIntegration = true;
  };

  services = {
    displayManager.noctalia-greeter = {
      enable = true;
      settings.keyboard.layout = config.services.xserver.xkb.layout;
    };

    # Trash, disks and cameras in Nautilus
    gvfs.enable = true;
  };

  fonts.packages = [ pkgs.adwaita-fonts ];

  environment = {
    systemPackages = with pkgs; [
      # GNOME apps
      gnome-calculator
      gnome-console
      gnome-text-editor
      loupe
      nautilus
      papers
      showtime

      adwaita-icon-theme

      # Codecs for Nautilus properties and GNOME media apps (H.264/H.265, AAC…)
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
      gst_all_1.gst-plugins-ugly
      gst_all_1.gst-libav

      # Image and video thumbnails in Nautilus
      glycin-thumbnailer
      ffmpegthumbnailer
    ];

    sessionVariables = {
      # Nautilus' wrapper only bundles basic GStreamer plugins; point every GNOME
      # app at the system ones so the audio/video properties can read MP4
      GST_PLUGIN_SYSTEM_PATH_1_0 = "/run/current-system/sw/lib/gstreamer-1.0";

      # GTK 4 doesn't handle dead keys (´ + a) on Wayland without an input method
      GTK_IM_MODULE = "simple";
    };
  };
}
