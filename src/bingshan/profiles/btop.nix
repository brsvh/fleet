{
  home,
  ...
}:
{
  imports = [
    home.profiles.btop
  ];

  programs = {
    btop = {
      settings = {
        color_theme = "TTY";
        theme_background = false;
      };
    };
  };
}
