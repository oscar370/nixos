{ lib, pkgs, ... }:
let
  connector = "HDMI-1";
  mode = "1920x1080@72.002"; # Created by the video= kernel param in host/configuration.nix

  # monitors.xml only matches with the monitor's real serial number, so the mode
  # is applied through gdctl at login instead. `gdctl set` replaces the whole
  # layout: any additional monitor has to be added to the command.
  applyDisplayConfig = pkgs.writeShellApplication {
    name = "apply-display-config";
    runtimeInputs = [
      pkgs.mutter
      pkgs.gnugrep
    ];
    text = ''
      # Fails (and gets retried by systemd) while Mutter isn't on D-Bus yet
      state="$(gdctl show --modes)"

      for wanted in ${lib.escapeShellArg connector} ${lib.escapeShellArg mode}; do
        if ! grep -qwF -- "$wanted" <<< "$state"; then
          echo "$wanted is not available, leaving the display as is"
          exit 0
        fi
      done

      # The monitor is set to 0-255, but amdgpu sends limited range on TV modes
      gdctl set --logical-monitor --primary \
        --monitor ${lib.escapeShellArg connector} \
        --mode ${lib.escapeShellArg mode} \
        --rgb-range full
    '';
  };
in
{
  systemd.user.services.display-config = {
    Unit = {
      Description = "Set the monitor refresh rate and RGB range";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      StartLimitIntervalSec = 60;
      StartLimitBurst = 5;
    };

    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = lib.getExe applyDisplayConfig;
      Restart = "on-failure";
      RestartSec = 2;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
