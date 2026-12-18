{ pkgs, ... }:

{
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
      set clipboard=unnamedplus  " Yank/paste to/from system clipboard.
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
}
