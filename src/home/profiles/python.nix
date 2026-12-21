{
  config,
  home,
  lib,
  ...
}:
let
  inherit (config.xdg)
    cacheHome
    configHome
    dataHome
    stateHome
    ;

  inherit (lib)
    mkIf
    ;
in
{
  imports = [
    home.profiles.xdg
  ];

  home = {
    sessionVariables =
      mkIf config.home.preferXdgDirectories
        {
          IPYTHONDIR = "${configHome}/ipython";
          JUPYTER_CONFIG_DIR = "${configHome}/jupyter";
          JUPYTER_DATA_DIR = "${dataHome}/jupyter";
          MPLCONFIGDIR = "${configHome}/matplotlib";
          PYLINTHOME = "${cacheHome}/pylint";
          PYTHONPYCACHEPREFIX = "${cacheHome}/python/pycache";
          PYTHONSTARTUP = "${configHome}/python/startup.py";
          PYTHON_HISTORY = "${stateHome}/python/history";
        };
  };

  xdg = mkIf config.home.preferXdgDirectories {
    configFile = {
      "python/startup.py" = {
        text = ''
          def _configure_xdg_history():
              import sys

              # Python 3.13+ natively honors PYTHON_HISTORY in both _pyrepl and readline.
              if sys.version_info >= (3, 13):
                  return

              import atexit
              import os

              try:
                  import readline
              except ImportError:
                  return

              history = os.environ.get("PYTHON_HISTORY")
              if not history:
                  return

              os.makedirs(os.path.dirname(history), exist_ok=True)
              try:
                  readline.read_history_file(history)
              except OSError:
                  pass

              def _write_history():
                  try:
                      readline.write_history_file(history)
                  except OSError:
                      pass

              atexit.register(_write_history)


          _configure_xdg_history()
          del _configure_xdg_history
        '';
      };
    };

    stateFile = {
      # Ensure the parent directory exists; Python 3.13+ silently skips saving
      # PYTHON_HISTORY if its parent directory is missing.
      "python/.keep" = {
        text = ''
          This file is to keep the directory it belongs to exist.
        '';
      };
    };
  };
}
