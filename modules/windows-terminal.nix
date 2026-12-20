{ lib, pkgs, ... }:

let
  keybindings = [
    { id = null; keys = "ctrl+v"; }
  ];

  settingsGlob = "/mnt/c/Users/*/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json";

  mergeFilter = ''
    . as $current
    | .keybindings = reduce $bindings[] as $b (.keybindings // [];
        if any(.[]; .keys == $b.keys)
        then map(if .keys == $b.keys then $b else . end)
        else . + [$b]
        end)
    | if . == $current then empty else . end
  '';
in
{
  home.activation.windowsTerminalKeybindings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for settings in ${settingsGlob}; do
      [[ -f "$settings" ]] || continue
      merged="$(${lib.getExe pkgs.jq} --indent 4 \
        --argjson bindings ${lib.escapeShellArg (builtins.toJSON keybindings)} \
        ${lib.escapeShellArg mergeFilter} "$settings")" || {
        warnEcho "Could not update Windows Terminal keybindings in $settings"
        continue
      }
      if [[ -n "$merged" ]]; then
        verboseEcho "Updating Windows Terminal keybindings in $settings"
        if [[ ! -v DRY_RUN ]]; then
          printf '%s\n' "$merged" > "$settings"
        fi
      fi
    done
  '';
}
