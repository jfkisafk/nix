# Nix Darwin Config

## Table of Contents

- [Overview](#overview)
- [Features](#features)
  - [Packages](#packages)
  - [Hosts](#hosts)
  - [System](#system)
  - [Home Manager](#home-manager)
- [Installation](#installation)

## Overview

This project is a Nix configuration for my Mac. It's based on the [NixOS Darwin configuration](https://mynixos.com/nix-darwin). The `darkstar`
flake is the base MacOS configuration I use across all my Macs. This is written in a declarative and extensible way to support
Linux machines as well.

## Features

### Packages

- **System Packages (pkgs/system.nix)**: All the system packages are installed in _/run/current-system/sw/bin_. Home manager will use these glboal packages unless user defined packages are provided.
- **Fonts (pkgs/fonts.nix)**: The Nerd Font(s) that will be used for terminals/editors. You can find them in Font Book.
- **Brew and AppStore Apps (pkgs/brew.nix)**: This will install commands not present in nixpkgs. Plus, we install most applications via casks and AppStore.

### Hosts

- **darkstar**: This is the base configuration which specifies the environment and home directory for my Mac. The supported shells are zsh, fish and nushell.

### System

- **mac.nix**: Basic configuration for macOS to automatically define NSGlobal and other settings for the system.
- **activation.nix**: Activation scripts for the system. Currently used to:
  - setup the default shell to [Nushell](https://www.nushell.sh/)
  - generate an SSH key if one does not exist
  - upgrade and prune the [mise](https://mise.jdx.dev) language tools declared in _home/mise.nix_
  - install the `vim-herdr-navigation` plugin for herdr
  - write Rex's custom themes and program activity preferences

### Home Manager

> [!NOTE]
> Sets up the home directory for the user (_home/home.nix_).

It specifies the following configurations:

- **[Atuin](https://atuin.sh/)**: Shell history search with a rose pine theme defined inline.
- **AWS**: Configures AWS CLI profiles.
- **[Bat](https://github.com/sharkdp/bat)**: Syntax highlighting replacement for cat.
- **[btop](https://github.com/aristocratos/btop)**: Resource monitor in terminal. Rose pine colorscheme defined inline.
- **[Carapace](https://carapace.sh/)**: Autocomplete for the shell.
- **[Direnv](https://direnv.net/)**: Automatically loads environment variables.
- **Git**: Configures git with SSH signing, [delta](https://github.com/dandavison/delta) for better git diffs, and a comprehensive global gitignore.
- **[Nushell](https://www.nushell.sh/)**: Default shell. Atuin, carapace, direnv, mise, starship and zoxide hook in through their home-manager modules. Loads mise environment variables and defines extra keybindings and aliases. Ctrl+T opens a [herdr](https://github.com/stelo-labs/herdr) session.
- **[Starship](https://starship.rs/)**: Rose pine themed prompt, including a segment for this month's Claude Code spend (_home/scripts/llm-cost.nu_).
- **[mise](https://mise.jdx.dev)**: Global language toolchain: node, deno, dotnet, bun, yarn, python, poetry, java, rust, go, spectral, terraform.
- **[zoxide](https://github.com/ajeetdsouza/zoxide)**: Smarter `cd`, bound to `cd` itself.
- **[herdr](https://github.com/stelo-labs/herdr)**: Terminal workspace manager with a rose pine theme, tmux-style `ctrl+a` prefix, vim-aware ctrl+hjkl pane navigation, and sound alerts for agent completion and requests.
- **[Karabiner-Elements](https://karabiner-elements.pqrs.org)**: Caps Lock as Ctrl (Esc when tapped), Tab as Hyper (Tab when tapped), Left Ctrl as Cmd+Option, and Right Cmd+hjkl as arrow keys.
- **[Tmux](https://github.com/tmux/tmux)**: Configures tmux with rose pine status bar and custom keybindings and plugins.
- **[K9s](https://k9scli.io/)**: Kubernetes TUI with rose pine skin defined inline.
- **[superfile](https://superfile.netlify.app)**: Terminal file manager with its built-in rose pine theme, vim hotkeys, and a `y` Nushell wrapper that cds into the last directory on quit.
- **[Lazygit](https://github.com/jesseduffield/lazygit)**: Git UI for the terminal with rose pine theme.
- **[tuicr](https://tuicr.dev)**: Code review TUI with vim keybindings that exports comments to GitHub or as markdown for coding agents. Rose pine theme in _home/tuicr/themes/_.
- **[television](https://alexpasmantier.github.io/television/)**: Fuzzy finder (`tv`) with its built-in rose pine theme and community channels for Kubernetes, Docker, GitHub, git, Nushell history and processes.
- **[Ripgrep](https://github.com/BurntSushi/ripgrep)**: Faster grep replacement, configured for smart-case and hidden files.
- **[Claude Code](https://claude.com/product/claude-code)**: Anthropic's CLI agent, configured with rose pine theme, engineering/technical-writing rules, `gh` read-only permissions, Atuin history hooks, a status line showing rate-limit windows, and a `cost-ledger` mod (_home/claude-mods/_) that records spend for the Starship segment.
- **[Rex](https://www.superlogical.com/rex)**: Terminal workspace with app settings in _system/rex.nix_, themes built from Ghostty's rose pine themes (_home/rex/themes.json_), a tmux-style `ctrl+a` prefix with a resize mode, smart-splits ctrl+hjkl navigation shared with Neovim, a Claude Code session hook, and a resume rule that reopens Neovim after a server restart.
- **[Ghostty](https://ghostty.org)**: GPU-accelerated terminal emulator, themed rose pine (light/dark), JetbrainsMono Nerd Font.

> [!NOTE]
> Home manager also uses activation scripts to setup ssh keys for git signing and authentication.

## Installation

To install Nix OS, you can use:

```sh
sh <(curl -L https://nixos.org/nix/install)
```

**(Optional)** To check if Nix is installed, you can use:

```sh
nix-shell -p neofetch --run neofetch
```

Once Nix is installed, you can check out this repo and run the following command to install all the system packages,
brew casks, fonts and AppStore apps defined in the `darkstar` flake:

```sh
nix run nix-darwin --extra-experimental-features "nix-command flakes"  -- switch --flake .#darkstar
```

This will add `darwin-rebuild` to your path, so for further updates you can simply run:

```sh
sudo darwin-rebuild switch
```

The config links _/etc/nix-darwin_ to _/Volumes/nitro/nix_, and `darwin-rebuild` uses the flake there, so the command works from any directory. It picks `darkstar` from the hostname.

This command also sets up the home directory _/Users/stelo_. Home Manager runs as a nix-darwin module, so the same command applies changes under _home/_; there is no separate `home-manager switch`.
