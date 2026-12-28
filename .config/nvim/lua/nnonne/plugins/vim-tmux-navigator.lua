return {
  "christoomey/vim-tmux-navigator",
  cond = vim.env.TMUX ~= nil,
  event = "VeryLazy",
  init = function()
    vim.g.tmux_navigator_preserve_zoom = 1
  end,
}
