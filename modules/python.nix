{ config, pkgs, ... }:

{
  home.packages = [
    pkgs.python3
  ];

  home.sessionVariables = {
    PYTHONSTARTUP = "${config.xdg.configHome}/python/pythonstartup.py";
  };
}
