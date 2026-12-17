local function goto_definition()
  local word = vim.fn.expand("<cword>")
  if vim.bo.filetype == "cuda" and word:match("^__%w[%w_]*$") then
    -- clangd can point back to the call site for compiler builtins.
    local root = vim.env.CUDA_HOME or vim.env.CUDA_PATH or "/usr/local/cuda"
    local header = root .. "/include/crt/device_functions.h"
    if vim.fn.filereadable(header) == 1 then
      for line, text in ipairs(vim.fn.readfile(header)) do
        local col = text:find("%f[%w_]" .. word .. "%s*%(")
        if col and text:find("__device_builtin__", 1, true) then
          local pos = { line = line - 1, character = col - 1 }
          local loc = { uri = vim.uri_from_fname(header), range = { start = pos, ["end"] = pos } }
          if vim.lsp.util.show_document(loc, "utf-8", { focus = true, reuse_win = true }) then
            return
          end
        end
      end
    end
  end
  Snacks.picker.lsp_definitions()
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          keys = {
            { "gd", goto_definition, desc = "Goto Definition", has = "definition" },
          },
        },
        clangd = { mason = false },
      },
    },
  },
}
