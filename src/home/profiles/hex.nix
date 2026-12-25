{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      hex
    ];
  };
}
