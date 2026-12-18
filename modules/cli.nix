{ pkgs, ... }:

{
  home.packages = [
    pkgs.bat
    pkgs.eza
    pkgs.fzf
    pkgs.ripgrep
  ];
}
