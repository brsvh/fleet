{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      choose
    ];
  };
}
