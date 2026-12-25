{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      igrep
    ];
  };
}
