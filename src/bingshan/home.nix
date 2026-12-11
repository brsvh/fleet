{
  config,
  ...
}:
{
  home = {
    homeDirectory = "/home/${config.home.username}";
    stateVersion = "27.05";
    username = "bingshan";
  };
}
