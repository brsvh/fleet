{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      findutils
    ];
  };
}
