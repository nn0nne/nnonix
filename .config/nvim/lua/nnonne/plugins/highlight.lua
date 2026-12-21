return {
  'brenoprata10/nvim-highlight-colors',
  config = function()
    require("nvim-highlight-colors").setup({
      render = "background",
      enable_hex = true,
      enable_short_hex = true,
      enable_rgb = true,
      enable_hsl = true,
      enable_ansi = true,
      enable_hsl_without_function = true,
      enable_var_usage = true,
      enable_tailwind = true,
      -- Full clear + rescan on TextChanged/BufEnter is wasted work in markdown
      -- and in big buffers; the plugin supports skipping both.
      exclude_filetypes = { "markdown" },
      exclude_buffer = function(bufnr)
        return require("nnonne.util.bigfile").is_big(bufnr)
      end,
    })
  end
}

-- return {
--   "mikevskater/nvim-colorpicker",
--   dependencies = { "mikevskater/nvim-float" },
--   cmd = { "ColorPicker", "ColorPickerAtCursor", "ColorPickerMini" },
--   keys = {
--     { "<leader>cp", "<Plug>(colorpicker)",                  desc = "Color Picker" },
--     { "<leader>cc", "<Plug>(colorpicker-at-cursor)",        desc = "Pick at Cursor" },
--     { "<leader>cm", "<Plug>(colorpicker-mini)",             desc = "Mini Picker" },
--     { "<leader>ch", "<Plug>(colorpicker-highlight-toggle)", desc = "Toggle Highlighting" },
--   },
--   opts = {
--     alpha_enabled = true,
--     presets = { "web", "tailwind" },
--     highlight = {
--       enable = true,
--       filetypes = { "css", "scss", "html" },
--     },
--   },
--   config = function()
--     require("nvim-colorpicker").setup()
--   end
-- }
