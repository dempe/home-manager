{ pkgs, ... }:

{
  imports = [
    ../modules/base.nix
    ../modules/claude.nix
    ../modules/cli.nix
    ../modules/codex.nix
    ../modules/direnv.nix
    ../modules/emacs.nix
    ../modules/gh.nix
    ../modules/ghostty.nix
    ../modules/git.nix
    ../modules/go.nix
    ../modules/gpg.nix
    ../modules/homebrew.nix
    ../modules/htop.nix
    ../modules/karabiner.nix
    ../modules/neovim.nix
    ../modules/neovim-ai.nix
    ../modules/nethack.nix
    ../modules/node.nix
    ../modules/opencode.nix
    ../modules/python.nix
    ../modules/tmux.nix
    ../modules/zsh.nix
  ];

  home.homeDirectory = "/Users/cld";

  home.packages = [
    pkgs.awscli2
    pkgs.heroku
    pkgs.imagemagick
    pkgs.inetutils
    pkgs.mpv
    pkgs.rsync              # macOS ships an outdated version
    pkgs.syncthing
  ];

  programs.git.settings = {
    user.name = "dempe";
    user.email = "1382697+dempe@users.noreply.github.com";
  };

  programs.zsh.initContent = ''
    alias pbc=pbcopy

    # ImageMagick
    crop () {
        convert $1 -gravity South -chop 0x55 $1
    }

    url_decode () {
        ruby -e "require 'uri'; puts(URI.decode(\"$1\"))"
    }

    build_gem () {
        current_dir=$(pwd)
        cd $1; gem=$(bundle exec gem build *.gemspec | grep -i "file:" | awk {'print $2'})
        cp $1/$gem $2
        cd $2; gem install $gem
        cd $current_dir
    }
  '';
}
