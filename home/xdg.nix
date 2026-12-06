{ config, pkgs, ... }:
let
  inherit (config.home) homeDirectory;
  inherit (config.xdg)
    configHome
    dataHome
    stateHome
    cacheHome
    ;

  # Suggested by xdg-ninja
  xdgVariables = {
    CARGO_HOME = "${dataHome}/cargo";
    RUSTUP_HOME = "${dataHome}/rustup";
    DOTNET_CLI_HOME = "${dataHome}/dotnet";
    DOCKER_CONFIG = "${configHome}/docker";
    NPM_CONFIG_CACHE = "${cacheHome}/npm";
    NODE_REPL_HISTORY = "${stateHome}/node_repl_history";
    PYTHON_HISTORY = "${stateHome}/python_history";
    PULSE_COOKIE = "${configHome}/pulse/cookie";
    ANDROID_USER_HOME = "${dataHome}/android";
    # Java prints "Picked up _JAVA_OPTIONS" on every run while this is set
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${configHome}/java";
    # VSCodium keeps settings and extensions here instead of ~/.vscode-oss
    VSCODE_PORTABLE = "${dataHome}/vscodium";
    VSCODE_CLI_DATA_DIR = "${dataHome}/vscodium/cli";
  };
in
{
  xdg = {
    enable = true;

    userDirs = {
      enable = true;
      createDirectories = true;
      documents = "${homeDirectory}/Documentos";
      download = "${homeDirectory}/Descargas";
      pictures = "${homeDirectory}/Imágenes";
      videos = "${homeDirectory}/Vídeos";
      desktop = null;
      music = null;
      publicShare = null;
      templates = null;
      projects = null;
    };
  };

  # Home Manager modules use ~/.config instead of dotfiles when they can
  home.preferXdgDirectories = true;

  # Terminals (bash) and GUI apps started from the desktop
  home.sessionVariables = xdgVariables;
  systemd.user.sessionVariables = xdgVariables;

  programs = {
    bash = {
      historyFile = "${stateHome}/bash/history";
      # adb ignores ANDROID_USER_HOME for its keys
      shellAliases.adb = ''HOME="${dataHome}/android" adb'';
    };

    # Containers get their own HOME (<prefix>/<container name>) instead of
    # sharing the real one; `distrobox create --home` still overrides it
    distrobox.settings.container_home_prefix = "${dataHome}/distrobox/homes";
  };

  # Directories that are expected to exist but no program creates
  systemd.user.tmpfiles.rules = [
    "d ${stateHome}/bash - - - -" # programs.bash.historyFile above
    "d ${dataHome}/steam-home 0700 - - -" # steamHome in host/configuration.nix
  ];

  # Proton-GE from nixpkgs, visible to Steam and to launchers that scan compatibilitytools.d
  xdg.dataFile."Steam/compatibilitytools.d/${pkgs.proton-ge-bin.version}".source =
    pkgs.proton-ge-bin.steamcompattool;
}
