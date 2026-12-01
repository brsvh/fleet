{
  home,
  ...
}:
{
  imports = [
    home.profiles.trivial-tools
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
