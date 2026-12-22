{ config, ... }:

{
  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11"; # Please read the comment before changing.
  home.username = "cld";
  nixpkgs.config.allowUnfree = true;
  xdg.enable = true;

  home.sessionVariables = {
    LC_ALL = "en_US.UTF-8";
    LANG = "en_US.UTF-8";
    LANGUAGE = "en_US.UTF-8";
    LC_CTYPE = "en_US.UTF-8";
    LESSHISTFILE = "${config.xdg.dataHome}/less/history";
    HOME_MANAGER_BACKUP_EXT = "backup";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
