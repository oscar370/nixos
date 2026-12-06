{ lib, pkgs, ... }:
let
  # Power off every day at hour:00, warning warnMinutes before (1-59)
  hour = 20;
  warnMinutes = 5;
in
{
  systemd = {
    timers.daily-poweroff = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "${toString hour}:00";
        Unit = "poweroff.target";
      };
    };

    user = {
      timers.daily-poweroff-warn = {
        wantedBy = [ "timers.target" ];
        timerConfig.OnCalendar = "${toString (hour - 1)}:${toString (60 - warnMinutes)}";
      };

      services.daily-poweroff-warn = {
        serviceConfig.Type = "oneshot";
        script = ''
          ${lib.getExe' pkgs.libnotify "notify-send"} -u critical "Cierre del día" \
            "El dispositivo se apagará en ${toString warnMinutes} minutos"
        '';
      };
    };
  };
}
