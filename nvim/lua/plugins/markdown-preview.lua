return {
  {
    "iamcco/markdown-preview.nvim",
    lazy = false,
    build = [=[
      set -e
      cd app
      export PATH="${HOME}/.local/bin:$PATH"
      npm install --ignore-scripts --no-save --no-package-lock --no-audit --no-fund @chemzqm/neovim@5.7.9
      mkdir -p bin
      printf '%s\n' '#!/bin/sh' 'exec node "$(dirname "$0")/../index.js" "$@"' > bin/markdown-preview-linux
      chmod +x bin/markdown-preview-linux
    ]=],
    init = function()
      vim.g.mkdp_open_to_the_world = 0
      vim.g.mkdp_open_ip = "127.0.0.1"
      vim.g.mkdp_port = "31873"
      vim.g.mkdp_browserfunc = "ShowMarkdownPreviewURL"
      vim.cmd([[
        function! ShowMarkdownPreviewURL(url) abort
          let g:markdown_preview_url = a:url
          echom a:url
        endfunction
      ]])
    end,
    keys = {
      { "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Toggle Markdown Preview" },
    },
  },
}
