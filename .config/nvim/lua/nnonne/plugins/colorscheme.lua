return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      background = {
        light = "latte",
        dark = "mocha"
      },
      dim_inactive = {
        enabled = false,   -- dims the background color of inactive window
        shade = "dark",
        percentage = 0.15, -- percentage of the shade to apply to the inactive window
      },
    })
    vim.cmd.colorscheme "catppuccin-nvim"
  end
}


-- return {
--   "rose-pine/neovim",
--   name = "rose-pine",
--   config = function()
--     vim.cmd("colorscheme rose-pine-moon")
--   end
-- }

-- return {
--   "calind/selenized.nvim",
--   config = function()
--     vim.cmd("colorscheme selenized")
--   end
-- }

-- return {
--   "miikanissi/modus-themes.nvim",
--   config = function()
--     require("modus-themes").setup({
--       variants = {
--         modus_operandi = "default",
--         modus_vivendi = "default",
--       }
--     })
--     vim.cmd("colorscheme modus")
--
--     -- the `theme` switcher signals SIGUSR1 after rewriting the state file;
--     -- FocusGained catches switches missed while the session was suspended
--     local function reload_modus()
--       local path = vim.fn.expand("$HOME/.local/state/theme/current")
--       local lines = vim.fn.filereadable(path) == 1 and vim.fn.readfile(path) or {}
--       local want = lines[1] == "light" and "light" or "dark"
--       if vim.o.background ~= want then
--         vim.o.background = want
--         vim.cmd("colorscheme modus")
--       end
--     end
--
--     vim.api.nvim_create_autocmd("Signal", { pattern = "SIGUSR1", callback = reload_modus })
--     vim.api.nvim_create_autocmd("FocusGained", { callback = reload_modus })
--   end
-- }
