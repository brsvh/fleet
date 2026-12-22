{
  home,
  pkgs,
  ...
}:
{
  imports = [
    home.profiles.python
  ];

  home = {
    packages = with pkgs.python3Packages; [
      ipython
    ];
  };
}
