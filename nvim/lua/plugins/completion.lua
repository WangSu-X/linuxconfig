return {
  {
    "saghen/blink.cmp",
    -- The prebuilt Rust matcher cannot load with this host's libdl.
    opts = { fuzzy = { implementation = "lua" } },
  },
}
