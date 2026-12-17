return {
  {
    "folke/snacks.nvim",
    opts = {
      terminal = {
        win = {
          keys = { hide_slash = false, hide_underscore = false },
        },
        config = function(opts)
          -- Keep dedicated windows such as LazyGit in their own layout.
          if opts.win.style == "terminal" then
            opts.win.position = opts.win.position or "left"
            -- Split beside the code so Snacks doesn't divide the height with Explorer.
            if opts.win.position == "left" then
              opts.win.relative = "win"
              opts.win.on_buf = function(term)
                term.opts.win = require("snacks.picker.core.main").new():get()
              end
              opts.win.width = opts.win.width or function()
                return math.floor(vim.o.columns * 0.5)
              end
            end
          end
        end,
      },
    },
  },
}
