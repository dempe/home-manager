{ ... }:

{
  programs.delta = {
    enable = true;                     # Install delta and wire it up as the git pager
    enableGitIntegration = true;
    options = {
      navigate = true;                 # n/N to jump between diff sections
      side-by-side = true;             # Two-column diff view
      line-numbers = true;             # Show line numbers in diffs
    };
  };

  programs.git = {
    enable = true;

    settings = {
      alias = {
        a = "add";
        ac = "!git add . && git commit";
        b = "branch";
        c = "commit";
        co = "checkout";
        d = "diff";
        i = "init";
        l = "log --oneline --graph --decorate --all";
        p = "push";
        r = "rebase";
        s = "status";
      };
      commit.verbose = true;           # Show full diff in commit message editor
      core.editor = "nvim";            # Explicit editor (also set via $EDITOR by neovim module)
      diff.algorithm = "histogram";    # Better diffs, especially for moved code blocks
      fetch.prune = true;              # Auto-remove stale remote-tracking branches on fetch
      init.defaultBranch = "main";     # Default branch name for new repos
      merge.conflictStyle = "zdiff3";  # Show original text alongside both sides in conflicts
      pull.rebase = true;              # Rebase local commits on top of upstream instead of merging
      push.autoSetupRemote = true;     # Auto-track remote branch on first push (no -u needed)
      push.default = "current";        # Push current branch to same-named remote branch
      rebase.autoStash = true;         # Auto-stash dirty tree before rebase, re-apply after
      rerere.enabled = true;           # "Reuse recorded resolution" -- Remember conflict resolutions and auto-apply them next time
    };

    ignores = [
      "**/.claude/settings.local.json" # Claude Code local settings
      "**/.DS_Store"                   # macOS folder metadata (nested)
      "*.swp"                          # Vim swap files
      ".direnv"                        # direnv cache directory
      ".envrc"
      ".env"
      "shell.nix"
      ".DS_Store"                      # macOS folder metadata (root)
      ".idea/"                         # JetBrains IDE config
      "__pycache__/"                   # Python bytecode cache
      "result"                         # Nix build output symlink
      ".agents"                        # Custom dir I use for agent MD files
      ".projects"                      # Custom dir I use for projects/plans
    ];
  };
}
