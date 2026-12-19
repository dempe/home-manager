{ lib, pkgs, ... }:

let
  guard = pkgs.writeShellApplication {
    name = "gh";
    runtimeEnv.REAL_GH = lib.getExe pkgs.gh;
    text = builtins.readFile ../files/gh/guard.sh;
  };

  guardedGh = pkgs.symlinkJoin {
    inherit (pkgs.gh) pname version meta;
    paths = [ guard pkgs.gh ];
    postBuild = ''
      ${pkgs.runtimeShell} ${../files/gh/guard-test.sh} ${../files/gh/guard.sh}
    '';
  };
in
{
  programs.gh = {
    enable = true;
    package = guardedGh;

    settings.aliases = {
      new = "repo create --private";
      publish-local = "repo create --private --source=. --remote=origin --push";
      public-repos = "repo list dempe --visibility public --limit 1000";
    };
  };
}
