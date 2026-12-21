-- Directory that terminal commands should start in.
--
-- Needed because autocommands.lua cds to the project root on VimEnter, so
-- vim.fn.getcwd() no longer reflects where the open file actually lives.
local M = {}

---@param buf? integer
---@return string absolute directory
function M.get(buf)
  buf = buf or vim.api.nvim_get_current_buf()

  -- Inside a terminal, stay on that terminal's own dir, otherwise the cwd
  -- changes mid-session and snacks picks a different terminal id (a second
  -- terminal instead of toggling the first one).
  local term = vim.b[buf].snacks_terminal
  if vim.bo[buf].buftype == "terminal" then
    return (term and term.cwd) or vim.fn.getcwd()
  end

  if vim.bo[buf].buftype == "" then
    local name = vim.api.nvim_buf_get_name(buf)
    if name ~= "" then
      local dir = vim.fs.normalize(vim.fs.dirname(name))
      if dir ~= "" and vim.fn.isdirectory(dir) == 1 then
        return dir
      end
    end
  end

  return vim.fn.getcwd()
end

return M
