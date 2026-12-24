{
  home,
  pkgs,
  ...
}:
{
  imports = [
    home.profiles.antigravity-hub
  ];

  programs = {
    antigravity-hub = {
      package = pkgs.llm-agents.antigravity-hub;
    };
  };
}
