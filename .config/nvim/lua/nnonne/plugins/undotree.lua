return {
  {
    "mbbill/undotree",
    config = function()
      vim.cmd("packadd nvim.undotree")
      vim.keymap.set("n", "<leader>u", "<cmd>Undotree<cr>", { desc = "Toggle Undotree" })
    end,
  },
  {
    "kevinhwang91/nvim-fundo",
    dependencies = "kevinhwang91/promise-async",
    build = function() require("fundo").install() end,
    opts = {},
  }
}
