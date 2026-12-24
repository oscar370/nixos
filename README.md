# NixOS

Personal NixOS flake on `nixos-unstable`, with Home Manager as a NixOS module.

## Install

1. Get git and clone the repository to `~/.config/nixos` (the path `programs.nh.flake` expects in `host/configuration.nix`):

   ```bash
   nix-shell -p git
   git clone https://github.com/oscar370/nixos.git ~/.config/nixos
   cd ~/.config/nixos
   ```

2. Generate your hardware configuration (run it again whenever your hardware or mounts change):

   ```bash
   ./setup-hardware-config.sh
   ```

3. Adjust the configuration to your liking. At least review `username` and `hostName` in `flake.nix`, the locale settings in `host/`, and the user-specific settings (git identity, packages, directories) in `home/`. The `configuration.nix` generated during installation is a useful reference.

4. Build and reboot:

   ```bash
   sudo nixos-rebuild boot --flake ~/.config/nixos#<hostName>
   reboot
   ```

## Usage

| Command                 | Description                                  |
| ----------------------- | -------------------------------------------- |
| `nh os switch`          | Build and activate the configuration         |
| `nh os boot`            | Build and activate it on the next boot       |
| `nh os switch --update` | Update `flake.lock`, then build and activate |
| `nix fmt`               | Format every `.nix` file                     |

## Structure

| Path              | Contents                                                                 |
| ----------------- | ------------------------------------------------------------------------ |
| `flake.nix`       | Inputs, `username`, `hostName` and the list of modules                   |
| `host/`           | Desktop-independent NixOS configuration (anything that needs root)       |
| `home/`           | Home Manager: user apps, CLI and development tools, dotfiles             |
| `desktop/<name>/` | Desktop layer: NixOS module in `default.nix`, Home Manager in `home.nix` |

The desktop is a single line in `flake.nix` (`./desktop/gnome`); to use another one, add `desktop/<name>/` with the same layout and replace that line.
