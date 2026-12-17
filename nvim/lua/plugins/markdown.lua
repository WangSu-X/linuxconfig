return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    -- Register before FileType so Lazy doesn't run the Markdown ftplugin twice.
    lazy = false,
    opts = {
      enabled = true,
      preset = "lazy",
      file_types = { "markdown" },
      checkbox = { enabled = true },
      win_options = { conceallevel = { default = 2, rendered = 2 } },
    },
    config = function(_, opts)
      local markdown = require("render-markdown")
      markdown.setup(opts)
      require("md_screen").setup()
      Snacks.toggle({
        name = "Render Markdown",
        get = markdown.get,
        set = markdown.set,
      }):map("<leader>um")
    end,
  },
}
