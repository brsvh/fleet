{
  home,
  pkgs,
  ...
}:
{
  imports = [
    home.profiles.onlyoffice
  ];

  programs = {
    onlyoffice = {
      package =
        pkgs.onlyoffice-desktopeditors.override
          {
            # Pass individual Microsoft font packages so symlinkJoin exposes
            # per-file symlinks for ONLYOFFICE's FHS font directory copy.
            extraFontPackages = with pkgs.microsoftPackages; [
              arial
              bahnschrift
              calibri
              cambria
              cambria-math
              candara
              comic-sans-ms
              consolas
              constantia
              corbel
              courier-new
              dengxian
              ebrima
              fangsong
              franklin-gothic-medium
              gabriola
              gadugi
              georgia
              impact
              ink-free
              javanese-text
              kaiti
              leelawadee-ui
              lucida-console
              lucida-sans-unicode
              malgun-gothic
              marlett
              microsoft-himalaya
              microsoft-jhenghei
              microsoft-new-tai-lue
              microsoft-phagspa
              microsoft-sans-serif
              microsoft-tai-le
              microsoft-yahei
              microsoft-yi-baiti
              mingliu
              mongolian-baiti
              ms-gothic
              mv-boli
              myanmar-text
              nirmala
              palatino-linotype
              sans-serif-collection
              segoe-icons
              segoe-print
              segoe-script
              segoe-ui
              segoe-ui-symbols
              segoe-ui-variable
              simhei
              simsun
              sitka
              sylfaen
              symbol
              tahoma
              times-new-roman
              trebuchet-ms
              verdana
              webdings
              wingdings
              yu-gothic
            ];
          };
    };
  };
}
