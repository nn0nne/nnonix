return {
  "christoomey/vim-tmux-navigator",
  cond = vim.env.TMUX ~= nil,
  event = "VeryLazy",
}
