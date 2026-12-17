{ config, lib, pkgs, ... }:

let
  username = "cld";
in
{
  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11"; # Please read the comment before changing.
  home.username = username;
  home.homeDirectory = "/Users/${username}";
  nixpkgs.config.allowUnfree = true;
  xdg.enable = true;

  # Seed the configuration once so Karabiner can save later changes itself.
  home.activation.seedKarabinerConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    karabinerDir="${config.xdg.configHome}/karabiner"
    if [[ ! -e "$karabinerDir/karabiner.json" && ! -L "$karabinerDir/karabiner.json" ]]; then
      run mkdir -p "$karabinerDir"
      run install -m 600 "${./files/.config/karabiner/karabiner.json}" "$karabinerDir/karabiner.json"
    fi
  '';

  home.packages = [
    pkgs.aspell
    pkgs.aspellDicts.en
    pkgs.awscli2
    pkgs.bat
    pkgs.eza
    pkgs.fzf
    pkgs.gh
    pkgs.go
    pkgs.heroku
    pkgs.imagemagick
    pkgs.inetutils
    pkgs.mpv
    pkgs.opencode
    pkgs.python3
    pkgs.ripgrep
    pkgs.rsync              # macOS ships an outdated version
    pkgs.syncthing
  ];

  programs.gpg = {
    enable = true;
    # Hardening defaults adapted from the riseup.net OpenPGP Best Practices guide.
    settings = {
      # Prefer strong symmetric ciphers when *we* encrypt to others.
      personal-cipher-preferences = "AES256 AES192 AES";
      # Prefer SHA-2 family digests over the (broken) SHA-1 default.
      personal-digest-preferences = "SHA512 SHA384 SHA256";
      # Compression preference order; "Uncompressed" last as a fallback.
      personal-compress-preferences = "ZLIB BZIP2 ZIP Uncompressed";
      # Advertised preference list embedded in our key so others know what we accept.
      default-preference-list = "SHA512 SHA384 SHA256 AES256 AES192 AES ZLIB BZIP2 ZIP Uncompressed";
      # Use SHA-512 when signing keys/UIDs (default is SHA-1, which is unsafe).
      cert-digest-algo = "SHA512";
      # Hash used to mangle passphrases protecting secret keys.
      s2k-digest-algo = "SHA512";
      # Cipher used to encrypt secret keys at rest.
      s2k-cipher-algo = "AES256";
      # Force UTF-8 for UIDs and messages.
      charset = "utf-8";
      # Show full 64-bit key IDs; short IDs are trivially collidable.
      keyid-format = "0xlong";
      # When listing keys, show UID validity (helps spot untrusted UIDs).
      list-options = "show-uid-validity";
      verify-options = "show-uid-validity";
      # Always print fingerprints when listing keys -- the only safe identifier.
      with-fingerprint = true;
      # Reject signatures from subkeys that don't cross-sign their primary key.
      require-cross-certification = true;
      # Don't cache symmetric (passphrase-only) keys in the agent.
      no-symkey-cache = true;
      # Route operations through gpg-agent (required for pinentry, smartcards).
      use-agent = true;
      # Strip metadata that leaks software versions / comments from outputs.
      no-comments = true;
      no-emit-version = true;
      # Quieter CLI -- skip the copyright banner on every invocation.
      no-greeting = true;
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config = {
      whitelist.prefix = [ "${config.home.homeDirectory}/workspace" ];
    };
  };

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
      user.name = "dempe";
      user.email = "1382697+dempe@users.noreply.github.com";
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

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    withRuby = false;
    withPython3 = false;
    plugins = with pkgs.vimPlugins; [
      (nvim-treesitter.withPlugins (p: [
        p.bash
        p.blade
        p.css
        p.dockerfile
        p.go
        p.html
        p.javascript
        p.json
        p.lua
        p.markdown
        p.markdown-inline
        p.nix
        p.php
        p.python
        p.ruby
        p.rust
        p.toml
        p.tsx
        p.typescript
        p.vim
        p.vimdoc
        p.yaml
      ]))
      blink-cmp
      lean-nvim # Lean 4: LSP + goal-state infoview + unicode abbreviations
      minuet-ai-nvim
      nvim-treesitter-textobjects
      nvim-surround
      plenary-nvim # Required for telescope and lean.nvim
      telescope-nvim
vim-unimpaired
    ];
    extraConfig = ''
      autocmd VimEnter * if argc() == 0 | Ex | endif

      cnoremap sudow w !sudo tee % >/dev/null

      filetype on
      filetype plugin indent on
      syntax on

      set encoding=utf-8
      set fileencodings=ucs-bom,utf-8,cp936,big5,euc-jp,euc-kr,gb18030,latin1 " Set file encodings for file detection order.
      set noswapfile
      set clipboard=unnamed  " Yank/paste to/from system clipboard.
      set undofile           " Persist undo history across sessions.
      set ruler           " Show the line and column number of the cursor position, separated by a comma.
      set relativenumber  " Show numbers relative to current line, easier for manipulating text.
      set numberwidth=1   " set to minimum width between edge and line number
      set tabstop=2       " Number of spaces that a <Tab> in the file counts for.
      set shiftwidth=2    " Number of spaces to use for each step of (auto)indent.
      set showcmd         " Show (partial) command in status line.
      set number          " Show line numbers.
      set hlsearch        " When there is a previous search pattern, highlight all its matches.
      set incsearch       " While typing a search command, show immediately where the so far typed pattern matches.
      set ignorecase      " Ignore case in search patterns.
      set smartcase       " Override the 'ignorecase' option if the search pattern contains upper case characters.
      set autoindent      " Copy indent from current line when starting a new line.
      set expandtab       " Use the appropriate number of spaces to insert a <Tab>.
      set smarttab
      set showmatch
      set backspace=2
      set background=dark
      set foldmethod=expr
      set foldexpr=v:lua.vim.treesitter.foldexpr() " Use treesitter for folding
      set foldlevelstart=99 " Start with everything open

      colorscheme default

      let mapleader = "\<Space>"
      " Fuzzy search files, buffers, history via telescope
      nnoremap <Leader>o :Telescope find_files<CR>
      nnoremap <Leader>b :Telescope buffers<CR>
      nnoremap <Leader>h :Telescope oldfiles<CR>
      nnoremap <Leader>r :Telescope live_grep<CR>

      " Treesitter text objects:
      "   af/if  around/inside function    ac/ic  around/inside class
      "   aa/ia  around/inside argument    ]f/[f  next/prev function start
      "   ]c/[c  next/prev class start
      lua << EOF
        require('nvim-treesitter-textobjects').setup({ select = { lookahead = true }, move = { set_jumps = true } })
        local sel = require('nvim-treesitter-textobjects.select')
        local mov = require('nvim-treesitter-textobjects.move')
        vim.keymap.set({'x','o'}, 'af', function() sel.select_textobject('@function.outer', 'textobjects') end)
        vim.keymap.set({'x','o'}, 'if', function() sel.select_textobject('@function.inner', 'textobjects') end)
        vim.keymap.set({'x','o'}, 'ac', function() sel.select_textobject('@class.outer',    'textobjects') end)
        vim.keymap.set({'x','o'}, 'ic', function() sel.select_textobject('@class.inner',    'textobjects') end)
        vim.keymap.set({'x','o'}, 'aa', function() sel.select_textobject('@parameter.outer','textobjects') end)
        vim.keymap.set({'x','o'}, 'ia', function() sel.select_textobject('@parameter.inner','textobjects') end)
        vim.keymap.set('n', ']f', function() mov.goto_next_start('@function.outer',    'textobjects') end)
        vim.keymap.set('n', ']c', function() mov.goto_next_start('@class.outer',       'textobjects') end)
        vim.keymap.set('n', '[f', function() mov.goto_previous_start('@function.outer','textobjects') end)
        vim.keymap.set('n', '[c', function() mov.goto_previous_start('@class.outer',   'textobjects') end)
EOF
      lua require('telescope').setup({ defaults = { file_ignore_patterns = { "^.git/" } }, pickers = { find_files = { hidden = true } } })
      lua require('nvim-surround').setup()
      " Lean 4. Starts leanls via `lake serve` from PATH (no elan needed; Nix supplies the
      " toolchain per-project via a flake devShell). Only activates on .lean files.
      lua require('lean').setup({ mappings = true, abbreviations = { enable = true }, infoview = { autoopen = true, width = 60 } })
      nnoremap <Leader>i :LeanInfoviewToggle<CR>
      lua require('minuet').setup({ provider = 'openai_fim_compatible', provider_options = { openai_fim_compatible = { model = 'deepseek-v4-pro' } }, blink = { enable_auto_complete = false } })
      lua require('blink.cmp').setup({ keymap = { preset = 'default', ['<CR>'] = { 'select_and_accept', 'fallback' }, ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' }, ['<A-y>'] = { function(cmp) cmp.show({ providers = { 'minuet' } }) end } }, sources = { default = { 'lsp', 'path', 'snippets', 'buffer', 'minuet' }, providers = { minuet = { name = 'minuet', module = 'minuet.blink', score_offset = 8, async = true } } } })
      autocmd FileType bash,blade,css,dockerfile,go,html,javascript,javascriptreact,json,lua,markdown,nix,php,python,ruby,rust,sh,toml,typescript,typescriptreact,vim,help,yaml lua vim.treesitter.start()

      " Window/buffer navigation (matches Emacs leader map)
      nnoremap <Leader>jf :vnew<CR>
      nnoremap <Leader>jh <C-w>h
      nnoremap <Leader>jj <C-w>j
      nnoremap <Leader>jk <C-w>k
      nnoremap <Leader>jl <C-w>l
      nnoremap <Leader>jn :bnext<CR>
      nnoremap <Leader>jp :bprev<CR>
      nnoremap <Leader>jr <C-w>r
      nnoremap <Leader>jc :new<CR>
      nnoremap <Leader>jx :bd<CR>

      nnoremap <Leader>w :w<CR>
      nnoremap <Leader>x :x<CR>
      nnoremap <Leader>q :q<CR>
      nnoremap <silent> <C-l> :nohl<CR><C-l>
      nnoremap Q @a " Replay macro in reg a with "Q"
    '';
  };

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    # .zprofile is sourced before .zshrc
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
    '';
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true;
    initContent = ''
      # Local secrets (API keys, etc.) — NOT tracked by git, NOT in the Nix store
      [ -f "$HOME/.config/zsh/secrets.zsh" ] && source "$HOME/.config/zsh/secrets.zsh"
      alias nix-cleanup="nix-collect-garbage -d && nix store optimise"
      alias emacs="emacs -nw" # -nw required for emacs-nox to work
      alias v="nvim"
      alias ex="nvim -E"
      alias g="git"
      alias hm="home-manager"
      alias pbc=pbcopy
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

      # ImageMagick
      crop () {
          convert $1 -gravity South -chop 0x55 $1
      }

      url_decode () {
          ruby -e "require 'uri'; puts(URI.decode(\"$1\"))"
      }

      build_gem () {
          current_dir=$(pwd)
          cd $1; gem=$(bundle exec gem build *.gemspec | grep -i "file:" | awk {'print $2'})
          cp $1/$gem $2
          cd $2; gem install $gem
          cd $current_dir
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

  home.file = {
    ".config/opencode/opencode.json".source = ./files/.config/opencode/opencode.json;

    ".config/brew/Brewfile".text = ''
      # tap "Arthur-Ficial/tap"
      # brew "apfel"  # Apple Intelligence CLI wrapper

      brew "rom-tools"  # MAME CHD tools (chdman)

      cask "codex"
      cask "ghostty"
      cask "karabiner-elements"
      cask "obsidian"
      cask "qbittorrent"
      cask "retroarch-metal"
      cask "stats"
    '';

    ".claude/CLAUDE.md" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/files/.claude/CLAUDE.md";
      force = true;
    };
    ".claude/settings.json" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/files/.claude/settings.json";
      force = true;
    };
    ".claude/skills/dscope/SKILL.md".source = ./files/.claude/skills/dscope/SKILL.md;
    ".claude/skills/dplan/SKILL.md".source = ./files/.claude/skills/dplan/SKILL.md;
    ".claude/skills/dexecute/SKILL.md".source = ./files/.claude/skills/dexecute/SKILL.md;
    ".claude/skills/dexecuteplan/SKILL.md".source = ./files/.claude/skills/dexecuteplan/SKILL.md;
    ".claude/skills/dcheckimpl/SKILL.md".source = ./files/.claude/skills/dcheckimpl/SKILL.md;
    ".claude/skills/dcheckplan/SKILL.md".source = ./files/.claude/skills/dcheckplan/SKILL.md;
    ".claude/skills/dcheckchange/SKILL.md".source = ./files/.claude/skills/dcheckchange/SKILL.md;
    ".claude/skills/dcompleteplan/SKILL.md".source = ./files/.claude/skills/dcompleteplan/SKILL.md;
    ".claude/skills/clear/SKILL.md".source = ./files/.claude/skills/clear/SKILL.md;

    ".codex/skills/dscope/SKILL.md".source = ./files/.claude/skills/dscope/SKILL.md;
    ".codex/skills/dplan/SKILL.md".source = ./files/.claude/skills/dplan/SKILL.md;
    ".codex/skills/dexecute/SKILL.md".source = ./files/.claude/skills/dexecute/SKILL.md;
    ".codex/skills/dexecuteplan/SKILL.md".source = ./files/.claude/skills/dexecuteplan/SKILL.md;
    ".codex/skills/dcheckimpl/SKILL.md".source = ./files/.claude/skills/dcheckimpl/SKILL.md;
    ".codex/skills/dcheckplan/SKILL.md".source = ./files/.claude/skills/dcheckplan/SKILL.md;
    ".codex/skills/dcheckchange/SKILL.md".source = ./files/.claude/skills/dcheckchange/SKILL.md;
    ".codex/skills/dcompleteplan/SKILL.md".source = ./files/.claude/skills/dcompleteplan/SKILL.md;
    ".codex/skills/clear/SKILL.md".source = ./files/.claude/skills/clear/SKILL.md;
    ".config/emacs/init.el".source = ./files/.config/emacs/init.el;

    ".config/htop/htoprc" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/files/.config/htop/htoprc";
      force = true;
    };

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


    ".config/ghostty/shaders".source = ./files/.config/ghostty/shaders;

    ".nethackrc".text = ''
      SYMBOLS=S_boulder:0,S_corr:#,S_litcorr:#
      OPTIONS=windowtype:curses
      OPTIONS=align_message:bottom,align_status:right
      OPTIONS=autopickup:false
      OPTIONS=autoquiver:true
      OPTIONS=clicklook:true
      OPTIONS=hitpointbar:true
      OPTIONS=statushilites:true
      OPTIONS=disclose:yi ya yv yg yc
      CATNAME=Sombra
      DOGNAME=Ole Yeller
      OPTIONS=hilite_pet
      OPTIONS=hilite_pile
      OPTIONS=lit_corridor:true
      OPTIONS=menustyle:partial

      # Character
      #OPTIONS=name:Alrúna
      #OPTIONS=role:valkyrie
      #OPTIONS=race:human
      #OPTIONS=align:random

      OPTIONS=perm_invent:true
      #OPTIONS=petattr:t
      OPTIONS=pettype:cat
      OPTIONS=pickup_burden:Stressed
      OPTIONS=runmode:walk
      OPTIONS=showexp:true
      OPTIONS=showrace:true
      OPTIONS=showscore:true
      OPTIONS=time:true
    '';

  };

  home.sessionVariables = {
    LC_ALL = "en_US.UTF-8";
    LANG = "en_US.UTF-8";
    LANGUAGE = "en_US.UTF-8";
    LC_CTYPE = "en_US.UTF-8";
    HOMEBREW_BUNDLE_FILE = "${config.home.homeDirectory}/.config/brew/Brewfile";
    LESSHISTFILE = "${config.xdg.dataHome}/less/history";
    NODE_REPL_HISTORY = "${config.xdg.dataHome}/node/node_repl_history";
    NPM_CONFIG_CACHE = "${config.xdg.cacheHome}/npm";
    NPM_CONFIG_USERCONFIG = "${config.xdg.configHome}/npm/npmrc";
    PYTHONSTARTUP = "${config.xdg.configHome}/python/pythonstartup.py";
    YARN_CACHE_FOLDER = "${config.xdg.cacheHome}/yarn";
    YARN_CONFIG_DIR = "${config.xdg.configHome}/yarn";
    YARN_GLOBAL_FOLDER = "${config.xdg.dataHome}/yarn/global";
  };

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

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
