{ lib, pkgs, ... }:
let
  # The guide button does nothing while any of these is running, so it doesn't
  # overlap with their own use of the button. Each name has to match a folder or
  # file in the path of the running program.
  skipIfRunning = [
    "heroic"
    "steam"
  ];

  program = lib.getExe pkgs.heroic;

  gamepadLauncher =
    pkgs.writers.writePython3Bin "gamepad-launcher"
      {
        libraries = [ pkgs.python3Packages.evdev ];
        flakeIgnore = [ "E501" ];
      }
      ''
        import subprocess
        import sys
        from pathlib import Path
        from select import select

        from evdev import InputDevice, ecodes, list_devices

        RESCAN_SECONDS = 3

        program, *skip_if_running = sys.argv[1:]
        gamepads = {}


        def is_running(names):
            for cmdline in Path("/proc").glob("[0-9]*/cmdline"):
                try:
                    args = cmdline.read_bytes().decode(errors="replace").split("\0")
                except OSError:
                    continue  # The process has already exited
                # Wrapped programs show up as "<interpreter> <program>"
                for arg in args[:2]:
                    if not arg.startswith("-") and names & set(arg.split("/")):
                        return True
            return False


        def find_gamepads():
            for path in set(list_devices()) - gamepads.keys():
                try:
                    device = InputDevice(path)
                    if ecodes.BTN_MODE in device.capabilities().get(ecodes.EV_KEY, []):
                        gamepads[path] = device
                        print(f"Listening to {device.name}", flush=True)
                    else:
                        device.close()
                except OSError:
                    pass  # Disconnected while opening it


        def guide_pressed(device):
            return any(
                event.type == ecodes.EV_KEY and event.code == ecodes.BTN_MODE and event.value == 1
                for event in device.read()
            )


        while True:
            find_gamepads()
            for device in select(gamepads.values(), [], [], RESCAN_SECONDS)[0]:
                try:
                    pressed = guide_pressed(device)
                except OSError:
                    del gamepads[device.path]  # Disconnected
                    device.close()
                    continue
                if pressed and not is_running(set(skip_if_running)):
                    # Runs in its own unit, so restarting this service doesn't close it
                    subprocess.run(["${pkgs.systemd}/bin/systemd-run", "--user", "--collect", "--quiet", program])
      '';
in
{
  systemd.user.services.gamepad-launcher = {
    Unit = {
      Description = "Open a program with the gamepad's guide button";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = lib.escapeShellArgs (
        [
          (lib.getExe gamepadLauncher)
          program
        ]
        ++ skipIfRunning
      );
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
