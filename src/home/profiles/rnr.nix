{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      rnr
    ];
  };
}
