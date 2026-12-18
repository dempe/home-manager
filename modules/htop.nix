{ config, pkgs, ... }:

{
  home.packages = [
    pkgs.htop
  ];

  home.file = {
    ".config/htop/htoprc" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/files/.config/htop/htoprc";
      force = true;
    };
  };
}
