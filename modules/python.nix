{ config, pkgs, ... }:

{
  home.packages = [
    pkgs.python3
  ];

  home.file = {
    ".config/python/pythonstartup.py".source = ../files/.config/python/pythonstartup.py;
  };

  home.sessionVariables = {
    PYTHONSTARTUP = "${config.xdg.configHome}/python/pythonstartup.py";
  };
}
