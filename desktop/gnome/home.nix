{
  lib,
  pkgs,
  ...
}:
let
  cursor = {
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
  };

  # WORKAROUND: nixpkgs still ships PaperWM 148 (GNOME ≤ 50) because
  # extensions.gnome.org hasn't been updated; build v51.0.0 from GitHub until
  # it is. The warning shows up once nixpkgs moves past 148.
  paperwm =
    lib.warnIf (pkgs.gnomeExtensions.paperwm.version != "148")
      "nixpkgs updated PaperWM; the override in desktop/gnome/home.nix may no longer be needed"
      (
        pkgs.gnomeExtensions.paperwm.overrideAttrs {
          version = "51.0.0";
          src = pkgs.fetchFromGitHub {
            owner = "paperwm";
            repo = "PaperWM";
            tag = "v51.0.0";
            hash = "sha256-m01roFOC/iGHWlKer6X/Qn+MWDl6NJ1YG0KPz3IiqH4=";
          };
        }
      );
in
{
  home.packages = with pkgs; [
    morewaita-icon-theme
    gnome-tweaks
    file-roller
    unrar
  ];

  home.pointerCursor = cursor // {
    enable = true;
    dotIcons.enable = false;
  };

  # Installs and enables the extensions
  programs.gnome-shell = {
    enable = true;
    extensions = with pkgs.gnomeExtensions; [
      { package = appindicator; }
      { package = paperwm; }
      { package = clipboard-history; }
    ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/vnd.rar" = "org.gnome.FileRoller.desktop";
      "application/x-rar" = "org.gnome.FileRoller.desktop";
    };
  };

  dconf.settings = {
    # Appearance
    "org/gnome/desktop/interface" = {
      accent-color = "teal";
      color-scheme = "prefer-dark";
      icon-theme = "MoreWaita";
      cursor-theme = cursor.name;
      cursor-size = cursor.size;
    };

    "org/gnome/desktop/peripherals/mouse" = {
      accel-profile = "flat";
    };

    # Never sleep or dim
    "org/gnome/settings-daemon/plugins/power" = {
      sleep-inactive-ac-type = "nothing";
      idle-dim = false;
    };

    "org/gnome/desktop/session" = {
      idle-delay = lib.hm.gvariant.mkUint32 0;
    };

    # Wait longer before the "not responding" dialog (shader compilation, ENB…)
    "org/gnome/mutter" = {
      check-alive-timeout = lib.hm.gvariant.mkUint32 30000;
    };

    # Keybindings
    "org/gnome/desktop/wm/keybindings" = {
      close = [ "<Super>q" ];
    };

    "org/gnome/shell/keybindings" = {
      show-screenshot-ui = [ "<Shift><Super>s" ];
    };

    "org/gnome/settings-daemon/plugins/media-keys" = {
      home = [ "<Super>e" ];
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
      ];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
      name = "Open terminal";
      command = "kgx";
      binding = "<Super>t";
    };

    # PaperWM
    "org/gnome/shell/extensions/paperwm" = {
      disable-topbar-styling = true;
      show-focus-mode-icon = false;
      show-open-position-icon = false;
      show-window-position-bar = false;
      show-workspace-indicator = false;
    };

    "org/gnome/shell/extensions/paperwm/keybindings" = {
      take-window = [ "" ];
    };
  };
}
