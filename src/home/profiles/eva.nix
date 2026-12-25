{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      eva
    ];
  };
}
