{ config, pkgs, ... }:

{
  home.packages = [
    pkgs.claude-code
  ];

  home.file = {
    ".claude/CLAUDE.md" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/files/.claude/CLAUDE.md";
      force = true;
    };
    ".claude/settings.json" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/files/.claude/settings.json";
      force = true;
    };
    ".claude/skills/dscope/SKILL.md".source = ../files/.claude/skills/dscope/SKILL.md;
    ".claude/skills/dplan/SKILL.md".source = ../files/.claude/skills/dplan/SKILL.md;
    ".claude/skills/dexecute/SKILL.md".source = ../files/.claude/skills/dexecute/SKILL.md;
    ".claude/skills/dexecuteplan/SKILL.md".source = ../files/.claude/skills/dexecuteplan/SKILL.md;
    ".claude/skills/dcheckimpl/SKILL.md".source = ../files/.claude/skills/dcheckimpl/SKILL.md;
    ".claude/skills/dcheckplan/SKILL.md".source = ../files/.claude/skills/dcheckplan/SKILL.md;
    ".claude/skills/dcheckchange/SKILL.md".source = ../files/.claude/skills/dcheckchange/SKILL.md;
    ".claude/skills/dcompleteplan/SKILL.md".source = ../files/.claude/skills/dcompleteplan/SKILL.md;
    ".claude/skills/clear/SKILL.md".source = ../files/.claude/skills/clear/SKILL.md;
  };
}
