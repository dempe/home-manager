{ pkgs, ... }:

{
  home.packages = [
    pkgs.aspell
    pkgs.aspellDicts.en
  ];

  home.file = {
    ".config/emacs/init.el".source = ../files/.config/emacs/init.el;
  };

  programs.zsh.initContent = ''
    alias emacs="emacs -nw" # -nw required for emacs-nox to work
  '';
}
