{ pkgs, ... }:

{
  programs.tmux = {
    enable = true;
    prefix = "C-j";
    plugins = with pkgs.tmuxPlugins; [
      { plugin = tmux-sessionx; extraConfig = ''
        set -g @sessionx-bind 'w'
        set -g @sessionx-window-mode 'on'
      ''; }
    ];
    extraConfig = ''
      set -g status off
      set -g focus-events on
      set -g status-interval 5
      set -g automatic-rename-format '#{pane_current_path}'
      set -g status-style 'bg=#222222 fg=white'
      set -g status-right '%Y-%m-%d %H:%M:%S'
      set -g window-status-format '#[fg=green]#I#[fg=white]:#W'
      set -g window-status-current-format '#[fg=cyan,bold]#I:#W'
      set -g mouse on
      set -s set-clipboard on
      set -g allow-passthrough on

      bind-key r rotate-window
      bind-key f split-window -h -c "#{pane_current_path}"
      bind-key F split-window -c "#{pane_current_path}"
      bind-key q killp
      bind-key Q killw
      bind-key e switch-client -l

      set -g mode-keys vi
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-selection-and-cancel

      unbind-key j
      unbind-key k
      unbind-key h
      unbind-key l
      unbind-key i
      bind-key j select-pane -D
      bind-key k select-pane -U
      bind-key h select-pane -L
      bind-key l select-pane -R
      bind-key u select-pane -L \; select-pane -U
      bind-key i last-window
      bind-key n next-window
    '';
  };
}
