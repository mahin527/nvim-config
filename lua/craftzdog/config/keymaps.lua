local keymap = vim.keymap
local opts = { noremap = true, silent = true }

-- Do things without updating the registers
keymap.set("n", "x", '"_x')
keymap.set("n", "<leader>p", '"0p')
keymap.set("n", "<leader>c", '"_c')
keymap.set("v", "<leader>c", '"_c')
keymap.set("n", "<leader>d", '"_d')
keymap.set("v", "<leader>d", '"_d')

-- Increment/decrement
keymap.set("n", "+", "<C-a>")
keymap.set("n", "-", "<C-x>")

-- Delete a word backwards
keymap.set("n", "dw", 'vb"_d')

-- Select all
keymap.set("n", "<C-a>", "gg<S-v>G")

-- Disable continuations
keymap.set("n", "<leader>o", "o<Esc>^Da", opts)
keymap.set("n", "<leader>O", "O<Esc>^Da", opts)

-- Jumplist
keymap.set("n", "<C-m>", "<C-i>", opts)

-- New tab
keymap.set("n", "te", ":tabedit<CR>")
keymap.set("n", "<tab>", ":tabnext<CR>", opts)
keymap.set("n", "<s-tab>", ":tabprev<CR>", opts)

-- Split window
keymap.set("n", "ss", ":split<Return>", opts)
keymap.set("n", "sv", ":vsplit<Return>", opts)

-- Move window
keymap.set("n", "sh", "<C-w>h")
keymap.set("n", "sk", "<C-w>k")
keymap.set("n", "sj", "<C-w>j")
keymap.set("n", "sl", "<C-w>l")

-- Close hidden buffers
keymap.set("n", "<leader>bd", function()
  Craftzdog.editor.delete_hidden_buffers()
end, { desc = "Delete hidden buffers" })

-- Yank current file path
keymap.set("n", "<leader>yf", function()
  Craftzdog.editor.yank_relative_path_with_line()
end, { desc = "Yank relative path with line number" })

keymap.set("n", "<leader>yp", function()
  Craftzdog.editor.yank_absolute_path_with_line()
end, { desc = "Yank absolute path with line number" })

keymap.set("v", "<leader>cc", ":<C-u>lua require('craftzdog.utils.editor').copy_as_codeblock()<CR>")

keymap.set("n", "<leader>j", function()
  Craftzdog.editor.open_package_json()
end, { desc = "Open package.json in floating window" })

-- Move lines up/down (like VS Code's Alt+Up/Down)
keymap.set("n", "<A-Down>", "<cmd>move .+1<cr>==", { desc = "Move line down", silent = true })
keymap.set("n", "<A-Up>", "<cmd>move .-2<cr>==", { desc = "Move line up", silent = true })
keymap.set("i", "<A-Down>", "<esc><cmd>move .+1<cr>==gi", { desc = "Move line down", silent = true })
keymap.set("i", "<A-Up>", "<esc><cmd>move .-2<cr>==gi", { desc = "Move line up", silent = true })
keymap.set("x", "<A-Down>", ":move '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
keymap.set("x", "<A-Up>", ":move '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })

-- Delete the selection with Backspace/Delete (without touching the registers), like VS Code
keymap.set("x", "<BS>", '"_d', { desc = "Delete selection" })
keymap.set("x", "<Del>", '"_d', { desc = "Delete selection" })

-- Ctrl+Backspace deletes the previous word, like VS Code. Many terminals send <C-h> for it
-- instead of <C-BS>, so map both.
for _, lhs in ipairs({ "<C-BS>", "<C-h>" }) do
  keymap.set("i", lhs, "<C-w>", { desc = "Delete previous word" })
  keymap.set("n", lhs, '"_db', { desc = "Delete previous word" })
end

-- VS Code style clipboard / undo / editing keys (the terminal must pass the plain Ctrl keys through;
-- Ctrl+Shift+C/V stay the terminal's own copy/paste). Ctrl+S (save) is in plugins/keymaps.lua.
keymap.set("x", "<C-c>", '"+y', { desc = "Copy selection" })
keymap.set("n", "<C-c>", '"+yy', { desc = "Copy line" })
keymap.set("i", "<C-c>", '<C-o>"+yy', { desc = "Copy line" })
keymap.set("x", "<C-x>", '"+d', { desc = "Cut selection" })
keymap.set("n", "<C-x>", '"+dd', { desc = "Cut line" })
keymap.set("i", "<C-x>", '<C-o>"+dd', { desc = "Cut line" })
keymap.set("x", "<C-v>", '"+P', { desc = "Paste over selection" })
keymap.set("n", "<C-v>", '"+P', { desc = "Paste" })
keymap.set("i", "<C-v>", "<C-r><C-p>+", { desc = "Paste" })
keymap.set("c", "<C-v>", "<C-r>+", { desc = "Paste" })
keymap.set({ "i", "x" }, "<C-a>", "<Esc>gg<S-v>G", { desc = "Select all" })

keymap.set("n", "<C-z>", "u", { desc = "Undo" })
keymap.set("i", "<C-z>", "<C-o>u", { desc = "Undo" })
keymap.set("n", "<C-y>", "<C-r>", { desc = "Redo" })
keymap.set("i", "<C-y>", "<C-o><C-r>", { desc = "Redo" })

-- Ctrl+/ toggles comments (terminals send <C-_> for it)
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
  keymap.set("n", lhs, "gcc", { remap = true, desc = "Toggle comment" })
  keymap.set("x", lhs, "gc", { remap = true, desc = "Toggle comment" })
  keymap.set("i", lhs, "<C-o>gcc", { remap = true, desc = "Toggle comment" })
end

-- Ctrl+Delete deletes the next word
keymap.set("i", "<C-Del>", '<C-o>"_dw', { desc = "Delete next word" })
keymap.set("n", "<C-Del>", '"_dw', { desc = "Delete next word" })

-- Tab / Shift+Tab indent and dedent the selection (and Shift+Tab dedents in insert mode)
keymap.set("x", "<Tab>", ">gv", { desc = "Indent selection" })
keymap.set("x", "<S-Tab>", "<gv", { desc = "Dedent selection" })
keymap.set("i", "<S-Tab>", "<C-d>", { desc = "Dedent line" })

-- Shift+Alt+Up/Down duplicates the line / selection
keymap.set("n", "<A-S-Down>", "<cmd>copy .<cr>", { desc = "Duplicate line down", silent = true })
keymap.set("n", "<A-S-Up>", "<cmd>copy .-1<cr>", { desc = "Duplicate line up", silent = true })
keymap.set("i", "<A-S-Down>", "<cmd>copy .<cr>", { desc = "Duplicate line down", silent = true })
keymap.set("i", "<A-S-Up>", "<cmd>copy .-1<cr>", { desc = "Duplicate line up", silent = true })
keymap.set("x", "<A-S-Down>", ":copy '><cr>gv", { desc = "Duplicate selection down", silent = true })
keymap.set("x", "<A-S-Up>", ":copy '<-1<cr>gv", { desc = "Duplicate selection up", silent = true })

-- Shift+Arrow/Home/End select text like VS Code. Plain arrows end a selection started this way,
-- but extend one started with `v`/`V` (so 'keymodel' is not used: its "stopsel" ends both).
do
  -- { select key, plain motion it extends with }
  local keys = {
    { "S-Left", "Left" },
    { "S-Right", "Right" },
    { "S-Up", "Up" },
    { "S-Down", "Down" },
    { "S-Home", "Home" },
    { "S-End", "End" },
    { "C-S-Left", "C-Left" },
    { "C-S-Right", "C-Right" },
  }
  local pending, shift_selected = false, false

  vim.api.nvim_create_autocmd("ModeChanged", {
    pattern = "*:[vV\22]",
    callback = function()
      shift_selected, pending = pending, false
    end,
  })
  vim.api.nvim_create_autocmd("ModeChanged", {
    pattern = "[vV\22]:*",
    callback = function()
      if not vim.fn.mode():match("^[vV\22]") then
        shift_selected, pending = false, false
      end
    end,
  })

  for _, spec in ipairs(keys) do
    local sel, mv = "<" .. spec[1] .. ">", "<" .. spec[2] .. ">"
    keymap.set("n", sel, function()
      pending = true
      return "v" .. mv
    end, { expr = true, remap = false, desc = "Select with " .. sel })
    keymap.set("i", sel, function()
      pending = true
      return "<C-o>v" .. mv
    end, { expr = true, remap = false, desc = "Select with " .. sel })
    keymap.set("x", sel, mv, { remap = false })
    keymap.set("x", mv, function()
      return (shift_selected and "<Esc>" or "") .. mv
    end, { expr = true, remap = false, desc = "Move (ends Shift selection)" })
  end
end
