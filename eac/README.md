# Easy Anti-Cheat Linux v2

Lets EAC Linux v2 games (Fortnite through Heroic + GE-Proton) run on this NixOS.
EAC only accepts a boot chain signed with keys it knows, so this module boots
NixOS through binaries signed by others:

```
firmware (Microsoft UEFI CA) -> shimx64.efi (Debian's, signed by Microsoft)
  -> grubx64.efi = systemd-boot signed by Debian -> NixOS' loader entries
  -> kernel + modules signed by Universal Blue (key enrolled as a MOK)
```

NixOS keeps writing the boot entries, so generations still show up in the menu.
Everything lives in this directory plus one line in `flake.nix`.

## What changes

| | Without `./eac` | With `./eac` |
| --- | --- | --- |
| Kernel | `linuxPackages_zen` | Bazzite's kernel signed by Universal Blue (`ublue-kernel/sources.json`) |
| Kernel params | — | `intel_iommu=on iommu.passthrough=0 lockdown=integrity sysctl.kernel.kexec_load_disabled=1` |
| ESP | NixOS' systemd-boot | + `EFI/debian/` (shim, MokManager, Debian's systemd-boot, Universal Blue's certificate) |
| Other | — | `nix-ld`, `/usr/lib/systemd/system` and `/usr/local/bin`, Heroic, `mokutil`, `efibootmgr`, `sbsigntool` |

With `lockdown=integrity` the kernel refuses unsigned modules (no
`boot.extraModulePackages`), writes to `/dev/mem` and CPU MSRs, kexec and
hibernation.

## Enable

1. In the firmware, check: Secure Boot can trust third-party / "Microsoft UEFI CA"
   (sometimes called "Other OS"), TPM 2.0 (fTPM) is on, and IOMMU (AMD-Vi) is on.
   Leave Secure Boot **off** for now. If Windows with BitLocker shares the
   machine, have its recovery key at hand before touching Secure Boot.
2. Add `./eac` to `flake.nix` and build for the next boot (the kernel changes):
   ```bash
   nh os boot
   ```
3. Add a firmware entry for shim. Find the ESP's disk and partition with
   `findmnt /boot` (e.g. `/dev/nvme0n1p1` is disk `/dev/nvme0n1`, part `1`):
   ```bash
   sudo efibootmgr --create --disk /dev/nvme0n1 --part 1 \
     --label "NixOS (shim)" --loader '\EFI\debian\shimx64.efi'
   ```
4. Queue Universal Blue's key for enrollment (choose a one-time password):
   ```bash
   sudo mokutil --import /boot/EFI/debian/ublue-kernel.der
   ```
5. Reboot into "NixOS (shim)". MokManager (blue screen) opens: *Enroll MOK* ->
   *Continue* -> *Yes* -> type the password -> *Reboot*.
6. Boot NixOS still with Secure Boot off and check `uname -r` shows
   `...ogc...fc45...`. Only then turn Secure Boot on in the firmware and boot
   "NixOS (shim)" again.
7. Check everything EAC looks at:
   ```bash
   mokutil --sb-state                       # SecureBoot enabled
   cat /sys/kernel/security/lockdown        # [integrity]
   cat /sys/kernel/security/lsm             # includes bpf
   cat /proc/cmdline                        # the four params above
   cat /proc/sys/kernel/tainted             # 0
   ls /dev/tpmrm0                           # TPM present
   sudo dmesg | grep -iE 'AMD-Vi|iommu' | head
   ```
8. Install Fortnite in Heroic with GE-Proton.

After later rebuilds, check `efibootmgr` still lists "NixOS (shim)" first: with
Secure Boot on, NixOS' own "Linux Boot Manager" is unsigned and won't start.

## Roll back

Generations built **without** this module use the unsigned zen kernel, which
shim refuses while Secure Boot is on. To boot one, turn Secure Boot off in the
firmware first; with it off, every generation boots from either entry.

## Update the kernel

The kernel doesn't follow `nix flake update`; it is pinned in
`ublue-kernel/sources.json`:

```bash
python3 eac/ublue-kernel/update.py
nh os boot && reboot
```

Do it regularly: this is the kernel's security updates. If Universal Blue
rotates its signing key, enroll the new `certs/public_key.der` from
https://github.com/ublue-os/akmods the same way (step 4).

## Remove

1. Remove `./eac` from `flake.nix`, delete this directory, then `nh os boot`.
   If `/boot/EFI/debian` is still there afterwards, delete it.
2. Turn Secure Boot off in the firmware (NixOS' own boot loader is unsigned).
3. Delete the shim entry: `sudo efibootmgr` to find its number, then
   `sudo efibootmgr --delete-bootnum --bootnum XXXX`.
4. Optional: `sudo mokutil --reset` clears the enrolled MOKs (harmless to keep).
5. Optional: delete what EAC and Heroic installed: `/usr/lib/systemd/system`,
   `/usr/local/bin`, `~/.config/heroic`, `~/Games/Heroic`.

Adapted from https://github.com/hilorioze/nixos-dotfiles (MIT, © hilorioze).
