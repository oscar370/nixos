{ pkgs, username, ... }:
let
  # Steam hardcodes dotfiles in $HOME (~/.steam, ~/.steampid, ~/.steampath…):
  # give it a HOME of its own so the real one stays clean
  steamHome = "/home/${username}/.local/share/steam-home";
in
{
  imports = [
    ./hardware-configuration.nix
    ./shutdown.nix
  ];

  # Boot
  boot = {
    kernelPackages = pkgs.linuxPackages_zen;
    kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.dirty_bytes" = 268435456;
      "vm.dirty_background_bytes" = 67108864;
      "vm.dirty_writeback_centisecs" = 1500;
    };

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    # Keep the HDA codec awake (avoids pops when audio starts)
    extraModprobeConfig = ''
      options snd_hda_intel power_save=0 power_save_controller=N
    '';
  };

  zramSwap.enable = true;

  # Nix
  nixpkgs.config.allowUnfree = true;

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      use-xdg-base-directories = true;
      auto-optimise-store = false;
    };

    optimise.automatic = false;
  };

  # Locale
  time.timeZone = "America/Mexico_City";
  i18n.defaultLocale = "es_MX.UTF-8";
  console.useXkbConfig = true;

  # Networking
  networking = {
    hostName = "nixos";
    networkmanager = {
      enable = true;
      dns = "none";
      wifi.powersave = false;
    };
  };

  # Users
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    extraGroups = [
      "networkmanager"
      "wheel"
      "podman"
      "camera"
    ];
  };

  # Programs
  programs = {
    nix-ld.enable = true;
    ssh.enableAskPassword = false;
    gphoto2.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    nh = {
      enable = true;
      flake = "/home/${username}/.config/nixos";
      clean = {
        enable = true;
        extraArgs = "--keep 3";
      };
    };

    appimage = {
      enable = true;
      binfmt = true;

      package = pkgs.appimage-run.override {
        extraPkgs =
          pkgs: with pkgs; [
            libpng
            libpulseaudio
            xorg.libxkbfile
            libxkbcommon
            libglvnd
            xorg.xcbutilcursor
            xorg.xcbutilimage
            xorg.xcbutilkeysyms
            xorg.xcbutilrenderutil
            xorg.xcbutilwm
            nss
            alsa-lib
          ];
      };
    };

    steam = {
      enable = true;
      protontricks.enable = true;
      package = pkgs.steam.override {
        extraEnv.HOME = steamHome;
      };
    };
  };

  # Services
  services = {
    xserver.xkb.layout = "es";
    lact.enable = true;
    languagetool.enable = true;
    pulseaudio.enable = false;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    dnsmasq = {
      enable = true;
      settings = {
        server = [
          "1.1.1.1"
          "8.8.8.8"
        ];
        bogus-priv = true;
        domain-needed = true;
        cache-size = 1000;
      };
    };
  };

  environment.systemPackages = with pkgs; [
    distrobox
  ];

  # Catppuccin
  catppuccin = {
    enable = true;
    flavor = "mocha";
    accent = "lavender";
  };

  # Hardware
  hardware = {
    bluetooth.enable = true;
    amdgpu.overdrive.enable = true; # required by LACT
  };

  security.rtkit.enable = true;

  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true; # Creates a symlink from docker to podman
      defaultNetwork.settings.dns_enabled = true; # Required for containers under podman-compose to be able to talk to each other.
    };

    containers.registries.search = [ "docker.io" ];
  };

  system.stateVersion = "26.05";
}
