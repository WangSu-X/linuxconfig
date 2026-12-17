return {
  {
    "folke/flash.nvim",
    opts = {
      modes = { char = { keys = { "F", "t", "T", ";", "," } } },
    },
    keys = {
      { "s", false, mode = { "n", "x", "o" } },
      {
        "f",
        function()
          require("flash").jump()
        end,
        mode = { "n", "x", "o" },
        desc = "Flash",
      },
    },
  },
}
