# Coding Environment

## Neovim and LazyVim

The `nvim/` directory is a LazyVim configuration. Install Neovim, Git, a C compiler toolchain, Node.js, and clangd first. Install a CUDA toolkit when working on CUDA projects. Back up an existing `~/.config/nvim`, then link this directory there:

```sh
mv ~/.config/nvim ~/.config/nvim.backup
ln -s /path/to/linuxconfig/nvim ~/.config/nvim
nvim
```

Lazy.nvim installs the declared plugins on first launch. Review `nvim/lazy-lock.json` when updating plugins and commit intentional lockfile changes.

### Configured Plugins

- LazyVim provides the base editor, LSP integration, completion, formatting, and navigation.
- `nvim-lspconfig` configures clangd and adds CUDA builtin-definition navigation.
- `render-markdown.nvim` renders Markdown in the buffer and offers a toggle on `<leader>um`.
- `markdown-preview.nvim` starts a local Markdown preview with `<leader>cp`.
- Snacks image support previews common image formats in the terminal.
- `flash.nvim` provides the `f` jump mapping and custom character-search behavior.
- `blink.cmp` provides completion with the Lua fuzzy matcher.
- Snacks terminal settings provide the configured terminal layout and `<F12>` toggle.
- Treesitter parsers and Markdown spell settings cover common source and documentation formats.

The Markdown preview and image plugins depend on terminal capabilities and external tools. Install Node.js for Markdown preview. Image rendering depends on a compatible terminal graphics protocol and image conversion utilities.

### Keymaps and Editor Defaults

- `H` and `L` move to the start and end of a line.
- `<C-j>` and `<C-k>` move three lines at a time.
- `jj` exits insert mode.
- `<A-H>` and `<A-L>` switch tabs.
- `<F12>` toggles the Snacks terminal.
- `<leader>um` toggles rendered Markdown.
- `<leader>cp` toggles Markdown preview.

The editor uses literal tabs with four-column display width. When connected over SSH, clipboard integration uses OSC 52.

## Vim-Compatible Editors

The repository root retains `.vimrc`, `.ideavimrc`, and `.obsidian.vimrc` for users who need those environments. Review their plugin dependencies and IDE actions before copying them to another machine.

## Validation

Run `nvim --headless '+checkhealth' +qa` after the first plugin installation. Open a C++ or CUDA project to confirm clangd can locate the compiler and CUDA toolkit. Open a Markdown document to check rendering, preview, and image support.
