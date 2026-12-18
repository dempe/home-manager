{ config, ... }:

{
  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true;
    initContent = ''
      # Local secrets (API keys, etc.) — NOT tracked by git, NOT in the Nix store
      [ -f "$HOME/.config/zsh/secrets.zsh" ] && source "$HOME/.config/zsh/secrets.zsh"
      alias nix-cleanup="nix-collect-garbage -d && nix store optimise"
      alias v="nvim"
      alias ex="nvim -E"
      alias g="git"
      alias hm="home-manager"
      alias bd='cd ..'
      alias l='eza -la --git --icons'
      alias lsa='eza -a --icons'
      alias lsold='eza -la --sort oldest --icons'
      alias lsnew='eza -la --sort newest --icons'
      alias lssmall='eza -la --sort size --icons'
      alias lsbig='eza -la --sort size --reverse --icons'
      alias lst='eza --tree --icons'
      alias watch="watch -cd" # colorize that shit
      alias findf="find . -type f -name"
      alias findd="find . -type d -name"
      alias tmuxn='tmux new -A -s 0'
      alias his="history -i 0"
      alias gclean='git checkout main; git pull --rebase; git branch -d $(git branch --merged | rg -v "main")'
      alias gitcon='vim $(git diff --name-only --diff-filter=U --raw | tail -1)'

      c () {
        echo 'cd **\t'
      }

      HISTFILE="$HOME/.config/zsh/.zsh_history"
      HISTSIZE=100000
      SAVEHIST=100000

      autoload -Uz vcs_info
      precmd_functions+=( vcs_info )
      setopt PROMPT_SUBST

      zstyle ':vcs_info:*' enable git
      zstyle ':vcs_info:git:*' check-for-changes true
      zstyle ':vcs_info:git:*' unstagedstr ' %F{red}*%f'
      zstyle ':vcs_info:git:*' stagedstr ' %F{green}+%f'
      zstyle ':vcs_info:git:*' formats ' (%F{green}%b%f%u%c%m)'
      zstyle ':vcs_info:git:*' actionformats ' (%F{red}%b|%a%f%u%c%m)'
      zstyle ':vcs_info:git*+set-message:*' hooks git-untracked git-upstream

      +vi-git-untracked() {
        if git ls-files --others --exclude-standard | grep -q .; then
          hook_com[staged]+='%F{yellow}?%f'
        fi
      }

      +vi-git-upstream() {
        local ahead behind
        ahead=$(git rev-list "''${hook_com[branch]}@{upstream}..HEAD" 2>/dev/null | wc -l | tr -d ' ')
        behind=$(git rev-list "HEAD..''${hook_com[branch]}@{upstream}" 2>/dev/null | wc -l | tr -d ' ')
        [[ $ahead -gt 0 ]] && hook_com[misc]+=" %F{cyan}↑''${ahead}%f"
        [[ $behind -gt 0 ]] && hook_com[misc]+=" %F{magenta}↓''${behind}%f"
      }

      export PROMPT="%F{white}[%f%(?.%F{green}%?%f.%F{red}%?%f)%F{white}] %(?.%F{green}.%F{red})%D{%Y-%m-%dT%H:%M:%S}%f %F{blue}%n%f %F{green}%~%f\''${vcs_info_msg_0_} %F{white}λ%f"$'\n'

      echo -ne '\e[1 q' # Blinking block cursor

      bindkey -e # Use emacs key bindings
      WORDCHARS=''${WORDCHARS//[\/|]/} # Treat path and pipe separators as word boundaries.
      bindkey '^[[3~' delete-char # Forward delete key

      setopt BANG_HIST              # Treat the '!' character specially during expansion.
      setopt EXTENDED_HISTORY       # Write the history file in the ":start:elapsed;command" format.
      setopt SHARE_HISTORY          # Share history between all sessions (implies incremental append).
      setopt HIST_EXPIRE_DUPS_FIRST # Expire duplicate entries first when trimming history.
      setopt HIST_IGNORE_DUPS       # Don't record an entry that was just recorded again.
      setopt HIST_IGNORE_ALL_DUPS   # Delete old recorded entry if new entry is a duplicate.
      setopt HIST_FIND_NO_DUPS      # Do not display a line previously found.
      setopt HIST_IGNORE_SPACE      # Don't record an entry starting with a space.
      setopt HIST_SAVE_NO_DUPS      # Don't write duplicate entries in the history file.
      setopt HIST_REDUCE_BLANKS     # Remove superfluous blanks before recording entry.
      setopt HIST_VERIFY            # Don't execute immediately upon history expansion.
      setopt HIST_BEEP              # Beep when accessing nonexistent history.
      setopt IGNORE_EOF             # Prevent accidental Ctrl-D from closing the shell/tmux pane.
      setopt COMPLETE_ALIASES       # Autocomplete aliases
      setopt EXTENDED_GLOB
      unsetopt nomatch              # EXTENDED_GLOB treats '^' as a special character. This option tells zsh to ignore it when there is no match (e.g., HEAD^^).
      setopt DOTGLOB
      setopt auto_pushd             # Make cd push prev dir onto dir stack
      setopt completeinword
      setopt hash_list_all          # Whenever a command completion is attempted, make sure the entire command path is hashed first.
      setopt auto_cd                # If a command can't be evaluated, assume it's a dir
      #setopt correctall             # Autocorrect errors

      bindkey '^[[A' history-substring-search-up   # ANSI cursor keys
      bindkey '^[[B' history-substring-search-down
      bindkey '^[OA' history-substring-search-up   # application cursor keys (terminfo kcuu1)
      bindkey '^[OB' history-substring-search-down
      bindkey '^[a'  backward-word                 # option+a -> back a word
      bindkey '^[s'  forward-word                  # option+s -> forward a word

      # start menu completion only if it could find no unambiguous initial string
      zstyle ':completion:*:correct:*'       insert-unambiguous true
      zstyle ':completion:*:corrections'     format $'%{\e[0;31m%}%d (errors: %e)%{\e[0m%}'
      zstyle ':completion:*:correct:*'       original true
      # set format for warnings
      zstyle ':completion:*:warnings'        format $'%{\e[0;31m%}No matches for:%{\e[0m%} %d'

      # activate color-completion
      zstyle ':completion:*:default'         list-colors ''${(s.:.)LS_COLORS}

      # format on completion
      zstyle ':completion:*:descriptions'    format $'%{\e[0;34m%}%B%d%b%{\e[0m%}'

      # automatically complete 'cd -<tab>' and 'cd -<ctrl-d>' with menu
      zstyle ':completion:*:*:cd:*:directory-stack' menu yes select

      # insert all expansions for expand completer
      zstyle ':completion:*:expand:*'        tag-order all-expansions
      zstyle ':completion:*:history-words'   list false

      # activate menu
      zstyle ':completion:*:history-words'   menu yes

      # ignore duplicate entries
      zstyle ':completion:*:history-words'   remove-all-dups yes
      zstyle ':completion:*:history-words'   stop yes

      # match uppercase from lowercase
      zstyle ':completion:*'                 matcher-list 'm:{a-z}={A-Z}'

      # separate matches into groups
      zstyle ':completion:*:matches'         group 'yes'
      zstyle ':completion:*'                 group-name ""

      zstyle ':completion:*:messages'        format '%d'
      zstyle ':completion:*:options'         auto-description '%d'

      # describe options in full
      zstyle ':completion:*:options'         description 'yes'

      # on processes completion complete all user processes
      zstyle ':completion:*:processes'       command 'ps -au$USER'

      # offer indexes before parameters in subscripts
      zstyle ':completion:*:*:-subscript-:*' tag-order indexes parameters

      # provide verbose completion information
      zstyle ':completion:*'                 verbose true

      # recent (as of Dec 2007) zsh versions are able to provide descriptions
      # for commands (read: 1st word in the line) that it will list for the user
      # to choose from. The following disables that, because it's not exactly fast.
      zstyle ':completion:*:-command-:*:'    verbose false

      # define files to ignore for zcompile
      zstyle ':completion:*:*:zcompile:*'    ignored-patterns '(*~|*.zwc)'
      zstyle ':completion:correct:'          prompt 'correct to: %e'

      # Ignore completion functions for commands you don't have:
      zstyle ':completion::(^approximate*):*:functions' ignored-patterns '_*'

      # Provide more processes in completion of programs like killall:
      zstyle ':completion:*:processes-names' command 'ps c -u ''${USER} -o command | uniq'

      # complete manual by their section
      zstyle ':completion:*:manuals'    separate-sections true
      zstyle ':completion:*:manuals.*'  insert-sections   true
      zstyle ':completion:*:man:*'      menu yes select

      # provide .. as a completion
      zstyle ':completion:*' special-dirs ..

      # caching
      zstyle ':completion:*' completer _complete _approximate
      zstyle ':completion:*:approximate:*' max-errors 'reply=( $(( ($#PREFIX+$#SUFFIX)/3 )) numeric )'
      zstyle ':completion:*' menu select

      zstyle ':completion:*' use-cache yes
      zstyle ':completion::complete:*' cache-path $HOME/.cache/zsh
      mkdir -p $HOME/.cache/zsh

      # Dirstack handling
      DIRSTACKSIZE=''${DIRSTACKSIZE:-20}
      DIRSTACKFILE=''${DIRSTACKFILE:-''${ZDOTDIR:-''${XDG_CACHE_HOME/}}/.zdirs}

      export PATH="$HOME/.nix-profile/bin:$HOME/.local/bin:$PATH"
    '';
  };
}
