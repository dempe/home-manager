{ ... }:

{
  home.file = {
    ".config/ghostty/config".text = ''
      font-size = 16
      font-family = JetBrains Mono
      font-thicken

      foreground = ff0000
      background = 232c34
      foreground = 4af262
      background = 222222
      background = 000000

      cursor-style-blink = true
      fullscreen = true
      auto-update = check
      macos-option-as-alt = true

      # custom-shader = ~/.config/ghostty/shaders/bettercrt.glsl
      # custom-shader = ~/.config/ghostty/shaders/bloom.glsl
      # custom-shader = ~/.config/ghostty/shaders/glow.glsl
      # custom-shader = ~/.config/ghostty/shaders/in-game-crt.glsl
    '';

    ".config/ghostty/shaders".source = ../files/.config/ghostty/shaders;
  };
}
