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
