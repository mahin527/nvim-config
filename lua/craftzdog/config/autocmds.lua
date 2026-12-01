vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

vim.api.nvim_create_autocmd("WinEnter", {
  callback = function()
    vim.wo.cursorline = true
  end,
})

vim.api.nvim_create_autocmd("WinLeave", {
  callback = function()
    vim.wo.cursorline = false
  end,
})

-- Reload buffers that were changed on disk (e.g. by a coding agent)
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  callback = function()
    if vim.fn.mode() ~= "c" then
      vim.cmd("checktime")
    end
  end,
})

-- Quit with one :q even when the explorer sidebar is open: when the window being closed is the
-- last file window, quit everything instead of leaving Neovim open with only the tree.
-- (`qall` still refuses if any buffer has unsaved changes.)
vim.api.nvim_create_autocmd("QuitPre", {
  callback = function()
    if vim.bo.modified or vim.bo.filetype:find("^snacks_") then
      return
    end
    local file_windows = 0
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local config = vim.api.nvim_win_get_config(win)
      local filetype = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
      if config.relative == "" and not filetype:find("^snacks_") then
        file_windows = file_windows + 1
      end
    end
    if file_windows <= 1 and #vim.api.nvim_list_tabpages() == 1 then
      vim.schedule(function()
        pcall(vim.cmd, "qall")
      end)
    end
  end,
})
