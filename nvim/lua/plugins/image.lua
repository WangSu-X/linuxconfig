return {
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = true,
        formats = { "png", "jpg", "jpeg", "gif", "webp", "bmp", "tif", "tiff", "avif", "heic" },
        -- Keep Markdown images and math separate from the standalone viewer.
        doc = { enabled = false },
      },
    },
  },
}
