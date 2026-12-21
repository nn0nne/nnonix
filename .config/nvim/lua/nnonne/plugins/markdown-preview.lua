return {
  "ywsrock/nvim-md-preview",
  lazy = false, -- keep the commands available in every buffer (keys alone would lazy-load)
  -- NixOS: the release binary from :MdPreviewInstall can't run (dynamic linker), so build from source.
  build = function(plugin)
    local out = vim.fn.stdpath("data") .. "/nvim-md-preview-src"
    local r = vim.system({
      "nix-shell", "-p", "cargo", "rustc", "gcc", "curl", "--run",
      "bash download-libs.sh && cargo build --release --target-dir " .. vim.fn.shellescape(out),
    }, { cwd = plugin.dir, text = true }):wait()
    if r.code ~= 0 then error("md-preview build failed:\n" .. (r.stderr or "")) end
  end,
  config = function()
    require("md_preview").setup({
      binary = vim.fn.stdpath("data") .. "/nvim-md-preview-src/release/nvim-md-preview",
    })
  end,
  keys = {
    { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown: preview" },
    { "<leader>md", "<cmd>MdPreviewDiff<cr>",         desc = "Markdown: Git diff" },
    {
      "<leader>me",
      function()
        vim.ui.select({ "pdf", "docx", "html", "epub" }, { prompt = "Export as" }, function(format)
          if format then vim.cmd("MdPreviewExport " .. format) end
        end)
      end,
      desc = "Markdown: export",
    },
  },
}
