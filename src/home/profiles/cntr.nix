{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      cntr
    ];
  };
}
