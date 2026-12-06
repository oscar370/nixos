{
  config,
  pkgs,
  username,
  ...
}:
let
  homeDirectory = config.users.users.${username}.home;
  inherit (config.home-manager.users.${username}.xdg) dataHome;

  # Steam hardcodes dotfiles in $HOME (~/.steam, ~/.steampid, ~/.steampath…):
  # give it a HOME of its own so the real one stays clean.
  # The directory is created in home/xdg.nix
  steamHome = "${dataHome}/steam-home";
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
      auto-optimise-store = false; # See optimise.automatic below
    };

    # WORKAROUND(https://github.com/NixOS/nixpkgs/issues/444543): store
    # optimisation hardlinks Wine's identical winealsa.dll and winepulse.dll,
    # and Wine then loads the wrong one. Both settings are already false by
    # default; they are explicit so they don't get turned on by accident.
    optimise.automatic = false;
  };

  # Locale and keyboard
  time.timeZone = "America/Mexico_City";
  i18n.defaultLocale = "es_MX.UTF-8";
  services.xserver.xkb.layout = "es";
  console.useXkbConfig = true;

  # Networking
  networking = {
    hostName = "nixos";
    networkmanager = {
      enable = true;
      # Ignore the DNS announced by the ISP modem (it saturates and adds
      # latency); use the nameservers below instead
      dns = "none";
      wifi.powersave = false;
    };
    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
    ];
  };

  # Users
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    extraGroups = [
      "networkmanager"
      "wheel"
      "camera"
    ];
  };

  # Audio
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;
  };

  # Keep the HDA codec awake (avoids pops when audio starts)
  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=0 power_save_controller=N
  '';

  # GPU
  services.lact.enable = true;
  hardware.amdgpu.overdrive.enable = true; # Required by LACT

  # Peripherals
  hardware.bluetooth.enable = true;
  programs.gphoto2.enable = true;

  # Gaming
  programs.steam = {
    enable = true;
    protontricks.enable = true;
    package = pkgs.steam.override {
      extraEnv.HOME = steamHome;
    };
  };

  # Containers
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  # Tools
  services.languagetool.enable = true;

  programs.nh = {
    enable = true;
    flake = "${homeDirectory}/.config/nixos";
    clean = {
      enable = true;
      extraArgs = "--keep 3";
    };
  };

  # Home Manager
  # WORKAROUND(https://github.com/nix-community/home-manager/issues/10203):
  # remove once the issue is fixed
  systemd.services."home-manager-${username}".environment.GIO_USE_VFS = "local";

  system.stateVersion = "26.05";
}
