# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

A [Home Manager](https://github.com/nix-community/home-manager) configuration using Nix Flakes for user "cld" on an Apple Silicon Mac (`aarch64-darwin`). It declaratively manages dotfiles and user-level packages.

## Commands

```bash
# Apply the configuration (rebuild and switch)
home-manager switch --flake .

# Apply without switching (build only, to test)
home-manager build --flake .

# Update all flake inputs (nixpkgs, home-manager)
nix flake update

# Update a single input
nix flake update nixpkgs

# Check flake outputs
nix flake show
```

## Architecture

- **`flake.nix`** — Entry point. Declares inputs (`nixpkgs` from unstable, `home-manager`) and the single output: a Home Manager configuration for user `cld`.
- **`home.nix`** — All user configuration: vim plugins, managed dotfiles (via `home.file`), and `home.packages`. This is where most changes happen.
- **`files/`** — Raw dotfiles that are symlinked into `$HOME` via `home.file` entries in `home.nix`. Adding a file here requires a corresponding entry in `home.nix`.

## How Dotfiles Are Managed

Files under `files/` are referenced in `home.nix` like:

```nix
home.file.".aws/config".source = ./files/.aws/config;
```

This creates a symlink at `~/.aws/config` pointing to the Nix store path. To add a new dotfile: place it in `files/`, add the `home.file` entry in `home.nix`, then run `home-manager switch --flake .`.

## Vim Plugins

Vim plugins are managed via `programs.vim.plugins` in `home.nix` (not via a plugin manager in `.vimrc`). The `.vimrc` is loaded as extra config via `programs.vim.extraConfig`. Plugins available in `nixpkgs.vimPlugins` can be added directly to the list.
