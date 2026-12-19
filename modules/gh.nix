{ ... }:

{
  programs.gh = {
    enable = true;

    settings.aliases = {
      new = "repo create --private";
      publish-local = "repo create --private --source=. --remote=origin --push";
      public-repos = "repo list dempe --visibility public --limit 1000";
    };
  };
}
