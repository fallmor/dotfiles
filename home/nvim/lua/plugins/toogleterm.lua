return {
  "akinsho/toggleterm.nvim",
  version = "*",
  config = true,
  opts = {
    hide_numbers = true,
    -- these two options will force the terminal to always be in insert mode
    start_in_insert = true,
    persist_mode = true,
    size = 20,
    open_mapping = [[<c-t>]],
  },
}
