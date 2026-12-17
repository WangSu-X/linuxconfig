# Linux Development Environment

This repository is a setup handbook and a collection of portable configuration examples for a Linux development machine. Fill in machine-specific paths, proxy endpoints, model providers, and account details on the target server. Keep credentials and private configuration files out of Git.

## Setup Pipeline

1. Prepare the [system tools](docs/system-tools.md). Install ZSH, HerdR, lazygit, and a proxy client, then fill in the local settings.
2. Configure the [Codex agent](docs/agent.md). Install the CLI, sign in on the target machine, and select the required provider profile.
3. Set up the [coding environment](docs/coding.md). Install Neovim prerequisites and enable the LazyVim configuration from `nvim/`.

Each guide links to example files under `templates/`. Examples contain placeholders and need local values before use.

## Repository Layout

- `nvim/` contains the LazyVim configuration and plugin specifications.
- `templates/` contains example ZSH, Mihomo, Codex, HerdR, and lazygit settings.
- `docs/` contains setup and maintenance instructions for each pipeline stage.
- `.vimrc`, `.ideavimrc`, and `.obsidian.vimrc` preserve configurations for Vim-compatible editors.

## Privacy

Do not commit authentication files, subscription URLs, API keys, proxy credentials, server addresses, private paths, session history, or local machine state. Store secrets in the target machine's credential store or ignored local files.
