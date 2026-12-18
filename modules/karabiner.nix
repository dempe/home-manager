{ config, lib, ... }:

{
  # Seed the configuration once so Karabiner can save later changes itself.
  home.activation.seedKarabinerConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    karabinerDir="${config.xdg.configHome}/karabiner"
    if [[ ! -e "$karabinerDir/karabiner.json" && ! -L "$karabinerDir/karabiner.json" ]]; then
      run mkdir -p "$karabinerDir"
      run install -m 600 "${../files/.config/karabiner/karabiner.json}" "$karabinerDir/karabiner.json"
    fi
  '';
}
