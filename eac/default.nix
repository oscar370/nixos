# Easy Anti-Cheat Linux v2 (Fortnite through Heroic + GE-Proton).
#
# EAC only trusts a boot chain signed with known keys, and NixOS isn't one of
# them, so this borrows signed binaries for every stage it checks:
#   Microsoft-signed shim (Debian's) -> Debian-signed systemd-boot
#   -> kernel signed by Universal Blue (its key enrolled as a MOK)
# NixOS keeps writing the boot entries, so generations still work.
#
# Adapted from https://github.com/hilorioze/nixos-dotfiles (MIT, (c) hilorioze).
#
# To drop it: remove `./eac` from flake.nix and delete this directory; see
# README.md for the one-time firmware steps to undo.
{
  lib,
  pkgs,
  username,
  ...
}:
let
  debian-signed-boot = pkgs.callPackage ./debian-signed-boot.nix { };
  ublue-kernel = pkgs.callPackage ./ublue-kernel { };
in
{
  boot = {
    # Overrides the kernel in host/configuration.nix only while this module is imported
    kernelPackages = lib.mkForce (pkgs.linuxPackagesFor ublue-kernel);

    # Nothing loads it on demand, and without /dev/ntsync Proton falls back to
    # slower synchronization
    kernelModules = [ "ntsync" ];

    # NixOS' default initrd list asks for drivers this kernel doesn't build
    initrd.availableKernelModules = {
      pcips2 = lib.mkForce false;
      xhci_pci_prom21 = lib.mkForce false; # xhci_pci serves these controllers
    };

    # EAC reads these from the kernel command line, so they must be explicit
    # even where the kernel would already behave like this
    kernelParams = [
      "intel_iommu=on" # checked on AMD too
      "iommu.passthrough=0"
      "lockdown=integrity"
      "sysctl.kernel.kexec_load_disabled=1"
    ];

    # Shim only starts a file named grubx64.efi next to it, so Debian's
    # systemd-boot goes in under that name and reads NixOS' loader entries
    loader.systemd-boot.extraFiles = {
      "EFI/debian/shimx64.efi" = "${debian-signed-boot}/shimx64.efi";
      "EFI/debian/grubx64.efi" = "${debian-signed-boot}/systemd-bootx64.efi";
      "EFI/debian/mmx64.efi" = "${debian-signed-boot}/mmx64.efi"; # MokManager
      "EFI/debian/ublue-kernel.der" = ./ublue-kernel.der; # for enrolling from MokManager
    };
  };

  # The EAC service is an unpatched binary that updates itself
  programs.nix-ld.enable = true;

  # Games run inside the Steam Runtime container, and EAC's setup leaves it
  # to install and start its service on the host: through `flatpak-spawn
  # --host` (Flatpak's session helper) or the Steam client, then pkexec.
  # Without Flatpak, Heroic fails unless Steam happens to be running
  services.flatpak.enable = true;

  # Its installer drops a systemd unit and a binary here, and doesn't create them
  systemd.tmpfiles.rules = [
    "d /usr/lib/systemd/system 0755 root root -"
    "d /usr/local/bin 0755 root root -"
  ];

  # For mokutil and checking the boot chain
  environment.systemPackages = with pkgs; [
    efibootmgr
    mokutil
    sbsigntool
  ];

  home-manager.users.${username}.home.packages = [ pkgs.heroic ];
}
