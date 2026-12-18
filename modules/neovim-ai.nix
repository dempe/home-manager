{ lib, pkgs, ... }:

{
  programs.neovim = {
    plugins = [ pkgs.vimPlugins.minuet-ai-nvim ];
    extraConfig = lib.mkOrder 1200 ''
      lua require('minuet').setup({ provider = 'openai_fim_compatible', provider_options = { openai_fim_compatible = { model = 'deepseek-v4-pro' } }, blink = { enable_auto_complete = false } })
      lua << EOF
        blink_config.keymap['<A-y>'] = { function(cmp) cmp.show({ providers = { 'minuet' } }) end }
        table.insert(blink_config.sources.default, 'minuet')
        blink_config.sources.providers.minuet = { name = 'minuet', module = 'minuet.blink', score_offset = 8, async = true }
      EOF
    '';
  };
}
