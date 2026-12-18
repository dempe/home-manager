{ pkgs, ... }:

{
  home.packages = [
    pkgs.opencode
  ];

  home.file = {
    ".config/opencode/opencode.json".source = ../files/.config/opencode/opencode.json;
  };
}
