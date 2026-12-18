{ config, ... }:

{
  home.sessionVariables = {
    NODE_REPL_HISTORY = "${config.xdg.dataHome}/node/node_repl_history";
    NPM_CONFIG_CACHE = "${config.xdg.cacheHome}/npm";
    NPM_CONFIG_USERCONFIG = "${config.xdg.configHome}/npm/npmrc";
    YARN_CACHE_FOLDER = "${config.xdg.cacheHome}/yarn";
    YARN_CONFIG_DIR = "${config.xdg.configHome}/yarn";
    YARN_GLOBAL_FOLDER = "${config.xdg.dataHome}/yarn/global";
  };
}
