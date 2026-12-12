vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.mouse = ""

vim.opt.clipboard = "unnamedplus"

vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.iskeyword:append("-")

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 8

vim.opt.signcolumn = "yes"

vim.opt.cmdheight = 0
vim.opt.laststatus = 3

vim.opt.winborder = "rounded"

vim.opt.pumheight = 10
vim.opt.pumblend = 10

vim.opt.showmatch = true
vim.opt.matchtime = 2

vim.opt.title = true

vim.opt.fillchars:append({ diff = "/" })

vim.opt.ignorecase = true

-- Shift+Arrow/Home/End start a (visual) selection, plain movement keys end it, like VS Code
vim.opt.keymodel = "startsel,stopsel"
vim.opt.smartcase = true
vim.opt.path:append("**")

vim.opt.wildmode = { "longest:full", "full" }
vim.opt.wildignore:append({ "*/node_modules/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })

vim.opt.swapfile = false
vim.opt.writebackup = false
vim.opt.undofile = true
vim.opt.undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.fn.mkdir(vim.o.undodir, "p")

vim.opt.updatetime = 300
vim.opt.timeoutlen = 500
vim.opt.ttimeoutlen = 0

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99

require("vim._core.ui2").enable({
  msg = {
    target = "msg",
    targets = {
      typed_cmd = "cmd",
      search_cmd = "cmd",
      search_count = "cmd",
      completion = "cmd",
      wildlist = "cmd",
      confirm = "cmd",
      emsg = "pager",
      list_cmd = "pager",
      verbose = "pager",
      shell_cmd = "pager",
      shell_out = "pager",
      shell_err = "pager",
      shell_ret = "pager",
      progress = "pager",
    },
    msg = { height = 0.3, timeout = 5000 },
    pager = { height = 0.5 },
  },
})

-- ui2 reports one-line messages such as "5 lines yanked" with kind "list_cmd", which is routed to
-- the pager above (for :ls, :reg, ...). Entering the pager moves the cursor into it. Keep
-- multi-line list output in the pager, but show single-line messages in the plain msg window.
do
  local messages = require("vim._core.ui2.messages")
  local msg_show = messages.msg_show
  messages.msg_show = function(kind, content, ...)
    if kind == "list_cmd" then
      local text = {}
      for _, chunk in ipairs(content) do
        text[#text + 1] = chunk[2]
      end
      if not table.concat(text):find("\n") then
        kind = ""
      end
    end
    return msg_show(kind, content, ...)
  end
end

-- With ui2 and 'cmdheight' = 0, a message emitted by a typed command opens the pager window,
-- which steals focus: the "written" message of `:w` does this, so the next `:w` writes into the
-- pager instead of the file. A bare `:w` runs the silent, pager-aware save; all other forms
-- (`:w!`, `:wq`, `:w file`, `:write`) are left untouched.
vim.cmd([[cnoreabbrev <expr> w (getcmdtype() ==# ':' && getcmdline() ==# 'w') ? 'lua Craftzdog.editor.save()' : 'w']])
