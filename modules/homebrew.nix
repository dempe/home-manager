{ config, ... }:

{
  home.file = {
    ".config/brew/Brewfile".text = ''
      # tap "Arthur-Ficial/tap"
      # brew "apfel"  # Apple Intelligence CLI wrapper

      brew "rom-tools"  # MAME CHD tools (chdman)

      cask "codex"
      cask "ghostty"
      cask "karabiner-elements"
      cask "obsidian"
      cask "qbittorrent"
      cask "retroarch-metal"
      cask "stats"
    '';
  };

  home.sessionVariables = {
    HOMEBREW_BUNDLE_FILE = "${config.home.homeDirectory}/.config/brew/Brewfile";
  };

  programs.zsh = {
    # .zprofile is sourced before .zshrc
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
    '';
  };
}
