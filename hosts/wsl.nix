{ pkgs, ... }:

{
  imports = [
    ../modules/base.nix
    ../modules/claude.nix
    ../modules/cli.nix
    ../modules/direnv.nix
    ../modules/gh.nix
    ../modules/git.nix
    ../modules/htop.nix
    ../modules/neovim.nix
    ../modules/tmux.nix
    ../modules/windows-terminal.nix
    ../modules/zsh.nix
  ];

  home.homeDirectory = "/home/cld";
  targets.genericLinux.enable = true;
  targets.genericLinux.gpu.enable = false;

  nix.package = pkgs.nix;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  home.packages = [
    pkgs.wl-clipboard
  ];

  programs.git = {
    settings.user.useConfigOnly = true;
    includes = [
      { path = "~/.config/git/local"; }
      {
        condition = "gitdir:~/.config/home-manager/";
        contents.user = {
          name = "dempe";
          email = "1382697+dempe@users.noreply.github.com";
        };
      }
    ];
  };

  programs.zsh.initContent = ''
    alias pbc=wl-copy
  '';
}
