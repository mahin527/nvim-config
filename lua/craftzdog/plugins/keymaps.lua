local keymap = vim.keymap

local map = function(keymaps)
  for _, keymap_entry in ipairs(keymaps) do
    local lhs = keymap_entry[1]
    local rhs = keymap_entry[2]
    local mode = keymap_entry.mode or "n"
    local opts = {
      desc = keymap_entry.desc,
      silent = keymap_entry.silent ~= false,
      noremap = keymap_entry.noremap ~= false,
      expr = keymap_entry.expr,
      nowait = keymap_entry.nowait,
      buffer = keymap_entry.buffer,
    }
    keymap.set(mode, lhs, rhs, opts)
  end
end

-- File operations (current file / new files)
map({
  { "<leader>on", Craftzdog.editor.new_file_here, desc = "New file (next to current file)" },
  { "<leader>oN", Craftzdog.editor.new_file_root, desc = "New file (project root)" },
  { "<leader>od", Craftzdog.editor.delete_file, desc = "Delete current file (trash)" },
  {
    "<leader>or",
    function()
      require("snacks").rename.rename_file()
    end,
    desc = "Rename / move current file",
  },
  { "<leader>oc", Craftzdog.editor.duplicate_file, desc = "Duplicate current file" },
  {
    "<leader>oy",
    function()
      Craftzdog.editor.yank_name(":t")
    end,
    desc = "Yank file name",
  },
  {
    "<leader>oY",
    function()
      Craftzdog.editor.yank_name(":t:r")
    end,
    desc = "Yank file name without extension",
  },
  {
    "<C-s>",
    function()
      Craftzdog.editor.save()
    end,
    desc = "Save file",
    mode = { "n", "i", "v" },
  },
})

-- Oil - File explorer
map({
  {
    "sf",
    function()
      require("oil").open_float(nil, { preview = {} })
    end,
    desc = "Toggle file explorer",
  },
})

-- Snacks
local Snacks = require("snacks")
map({
  {
    "<leader>e",
    function()
      -- closed: open it, open but elsewhere: jump into it, already inside: close it
      local explorer = Snacks.picker.get({ source = "explorer" })[1]
      if not explorer then
        Snacks.explorer()
      elseif explorer:is_focused() then
        explorer:close()
      else
        explorer:focus("list")
      end
    end,
    desc = "Explorer sidebar: open / focus / close",
  },
  {
    "<leader>E",
    function()
      Snacks.explorer.reveal()
      local explorer = Snacks.picker.get({ source = "explorer" })[1]
      if explorer then
        explorer:focus("list")
      end
    end,
    desc = "Reveal current file in explorer",
  },
  { ";f", Snacks.picker.files, desc = "Find files" },
  { ";r", Snacks.picker.grep, desc = "Live grep" },
  { ";;", Snacks.picker.resume, desc = "Resume picker" },
  {
    "\\\\",
    function()
      Snacks.picker.buffers({
        confirm = function(picker, item)
          picker:close()
          if not item then
            return
          end
          vim.schedule(function()
            for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
              for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
                if vim.api.nvim_win_get_buf(win) == item.buf then
                  vim.api.nvim_set_current_tabpage(tab)
                  vim.api.nvim_set_current_win(win)
                  return
                end
              end
            end
            vim.api.nvim_set_current_buf(item.buf)
          end)
        end,
      })
    end,
    desc = "List buffers",
  },
  { ";e", Snacks.picker.diagnostics, desc = "Diagnostics" },
  { ";n", Snacks.picker.notifications, desc = "Notifications" },
  {
    ";h",
    function()
      if not Snacks.git.get_root() then
        vim.notify("Not a git repository (run `git init` to start one)", vim.log.levels.WARN)
        return
      end
      Snacks.picker.git_diff()
    end,
    desc = "Git Diff (Hunks)",
  },
  {
    "]]",
    function()
      Snacks.words.jump(vim.v.count1)
    end,
    desc = "Next Reference",
    mode = { "n", "t" },
  },
  {
    "[[",
    function()
      Snacks.words.jump(-vim.v.count1)
    end,
    desc = "Prev Reference",
    mode = { "n", "t" },
  },
})

-- LSP
map({
  {
    "gI",
    function()
      local clients = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })
      if #clients > 0 then
        local params = vim.lsp.util.make_position_params(0, "utf-16")
        clients[1]:request("workspace/executeCommand", {
          command = "typescript.goToSourceDefinition",
          arguments = { params.textDocument.uri, params.position },
        }, function(err, result)
          if err then
            vim.notify("goToSourceDefinition: " .. err.message, vim.log.levels.ERROR)
            return
          end
          if result and #result > 0 then
            vim.lsp.util.show_document(result[1], "utf-16", { focus = true })
          else
            vim.notify("No source definition found", vim.log.levels.INFO)
          end
        end, 0)
      else
        vim.lsp.buf.implementation()
      end
    end,
    desc = "Goto Source Definition / Implementation",
  },
  {
    "gd",
    function()
      Snacks.picker.lsp_definitions({ jump = { reuse_win = false } })
    end,
    desc = "LSP Goto Definition",
  },
  { "gD", Snacks.picker.lsp_declarations, desc = "LSP Goto Declaration" },
  { "gy", Snacks.picker.lsp_type_definitions, desc = "LSP Goto T[y]pe Definition" },
  { "gr", Snacks.picker.lsp_references, desc = "LSP Goto Definition" },
  { "K", vim.lsp.buf.hover, desc = "Hover" },
  { "gK", vim.lsp.buf.signature_help, desc = "Signature Help" },
  {
    "<c-k>",
    vim.lsp.buf.signature_help,
    desc = "Signature Help",
    mode = "i",
  },
  {
    "<c-j>",
    function()
      vim.diagnostic.jump({ count = 1, float = true })
    end,
    desc = "Jump to next diagnostic",
    mode = "n",
  },
  {
    "<leader>ca",
    vim.lsp.buf.code_action,
    desc = "Code Action",
    mode = { "n", "x" },
  },
  { "<leader>cr", vim.lsp.buf.rename, desc = "Rename" },
  {
    "<leader>f",
    function()
      require("conform").format()
    end,
    desc = "Format code",
    mode = { "n", "x" },
  },
})

-- Snacks
map({
  { "<leader>cl", Snacks.picker.lsp_config, desc = "Lsp Info" },
  { "<leader>cR", Snacks.rename.rename_file, desc = "Rename File" },
  { ";c", Snacks.picker.lsp_incoming_calls, desc = "LSP incoming calls" },
  {
    ";g",
    function()
      require("craftzdog.utils.lazygit").open()
    end,
    desc = "Lazygit",
  },
})

-- Gitsigns
map({
  {
    "<leader>gb",
    function()
      require("gitsigns").blame_line()
    end,
    desc = "Blame current line",
  },
  {
    "<leader>gB",
    function()
      require("gitsigns").blame()
    end,
    desc = "Blame buffer",
  },
  {
    "<leader>go",
    function()
      local async = require("gitsigns.async")
      local cache = require("gitsigns.cache").cache

      async.run(function()
        local bufnr = vim.api.nvim_get_current_buf()
        local lnum = vim.api.nvim_win_get_cursor(0)[1]
        local bcache = cache[bufnr]
        if not bcache then
          return
        end

        bcache:get_blame(lnum)
        local blame = bcache.blame
        if not blame or not blame.entries or not blame.entries[lnum] then
          return
        end

        local info = blame.entries[lnum]
        local sha = info.commit.sha

        if tonumber("0x" .. sha:sub(1, 8)) == 0 then
          vim.notify("Line not committed yet", vim.log.levels.WARN)
          return
        end

        vim.cmd.tabnew()
        require("gitsigns.actions.diffthis").show(bufnr, sha, info.filename)
        async.schedule()
        pcall(vim.api.nvim_win_set_cursor, 0, { info.orig_lnum or lnum, 0 })
      end)
    end,
    desc = "Open file from blamed commit",
  },
  {
    "<leader>gs",
    function()
      local gs = require("gitsigns")
      if #(gs.get_hunks() or {}) > 0 then
        gs.stage_buffer()
      else
        gs.reset_buffer_index()
      end
    end,
    desc = "Toggle stage buffer",
  },
  {
    "<leader>gh",
    function()
      require("gitsigns").stage_hunk()
    end,
    desc = "Toggle stage hunk",
  },
})

-- MiniDiff
map({
  {
    "<leader>gd",
    function()
      require("mini.diff").toggle_overlay()
    end,
    desc = "Toggle MiniDiff overlay",
  },
})

-- CodeDiff
map({
  { "<leader>dv", "<cmd>CodeDiff<cr>", desc = "Toggle CodeDiff" },
  { "<leader>dh", "<cmd>CodeDiff history %<cr>", desc = "File history (current file)" },
  { "<leader>dH", "<cmd>CodeDiff history<cr>", desc = "File history (repo)" },
})

-- TypeScript source actions
local source_action = function(kind)
  return function()
    vim.lsp.buf.code_action({ apply = true, context = { only = { kind }, diagnostics = {} } })
  end
end
map({
  { "<leader>co", source_action("source.organizeImports"), desc = "Organize imports" },
  { "<leader>cu", source_action("source.removeUnusedImports"), desc = "Remove unused imports" },
  { "<leader>cM", source_action("source.addMissingImports.ts"), desc = "Add missing imports" },
})

-- Flash
map({
  {
    "gs",
    function()
      require("flash").jump()
    end,
    desc = "Flash jump",
    mode = { "n", "x", "o" },
  },
  {
    "gS",
    function()
      require("flash").treesitter()
    end,
    desc = "Flash treesitter select",
    mode = { "n", "x", "o" },
  },
})

-- Treesitter text objects
local select = function(query)
  return function()
    require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
  end
end
map({
  { "af", select("@function.outer"), desc = "Around function", mode = { "x", "o" } },
  { "if", select("@function.inner"), desc = "Inside function", mode = { "x", "o" } },
  { "ac", select("@class.outer"), desc = "Around class", mode = { "x", "o" } },
  { "ic", select("@class.inner"), desc = "Inside class", mode = { "x", "o" } },
  { "aa", select("@parameter.outer"), desc = "Around argument", mode = { "x", "o" } },
  { "ia", select("@parameter.inner"), desc = "Inside argument", mode = { "x", "o" } },
})

-- Debug (nvim-dap)
local dap = function()
  return require("dap")
end
map({
  {
    "<F5>",
    function()
      dap().continue()
    end,
    desc = "Debug: start/continue",
  },
  {
    "<F9>",
    function()
      dap().toggle_breakpoint()
    end,
    desc = "Debug: toggle breakpoint",
  },
  {
    "<F10>",
    function()
      dap().step_over()
    end,
    desc = "Debug: step over",
  },
  {
    "<F11>",
    function()
      dap().step_into()
    end,
    desc = "Debug: step into",
  },
  {
    "<F12>",
    function()
      dap().step_out()
    end,
    desc = "Debug: step out",
  },
  {
    "<leader>xb",
    function()
      dap().toggle_breakpoint()
    end,
    desc = "Toggle breakpoint",
  },
  {
    "<leader>xB",
    function()
      dap().set_breakpoint(vim.fn.input("Condition: "))
    end,
    desc = "Conditional breakpoint",
  },
  {
    "<leader>xc",
    function()
      dap().continue()
    end,
    desc = "Start/continue",
  },
  {
    "<leader>xr",
    function()
      dap().run_last()
    end,
    desc = "Run last",
  },
  {
    "<leader>xt",
    function()
      dap().terminate()
    end,
    desc = "Terminate",
  },
  {
    "<leader>xu",
    function()
      require("dapui").toggle()
    end,
    desc = "Toggle debug UI",
  },
  {
    "<leader>xe",
    function()
      require("dapui").eval()
    end,
    desc = "Evaluate",
    mode = { "n", "x" },
  },
})

-- Test (neotest)
local neotest = function()
  return require("neotest")
end
map({
  {
    "<leader>tn",
    function()
      neotest().run.run()
    end,
    desc = "Run nearest test",
  },
  {
    "<leader>tf",
    function()
      neotest().run.run(vim.fn.expand("%"))
    end,
    desc = "Run file tests",
  },
  {
    "<leader>tl",
    function()
      neotest().run.run_last()
    end,
    desc = "Run last test",
  },
  {
    "<leader>td",
    function()
      neotest().run.run({ strategy = "dap" })
    end,
    desc = "Debug nearest test",
  },
  {
    "<leader>tS",
    function()
      neotest().run.stop()
    end,
    desc = "Stop test",
  },
  {
    "<leader>ts",
    function()
      neotest().summary.toggle()
    end,
    desc = "Toggle test summary",
  },
  {
    "<leader>to",
    function()
      neotest().output.open({ enter = true })
    end,
    desc = "Test output",
  },
  {
    "<leader>tO",
    function()
      neotest().output_panel.toggle()
    end,
    desc = "Test output panel",
  },
  {
    "<leader>tw",
    function()
      neotest().watch.toggle(vim.fn.expand("%"))
    end,
    desc = "Watch file tests",
  },
})

-- Claude Code
map({
  { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
  { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
  { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude session" },
  { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude session" },
  { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer to Claude" },
  { "<leader>as", "<cmd>ClaudeCodeSend<cr>", desc = "Send selection to Claude", mode = "v" },
  { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept Claude diff" },
  { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny Claude diff" },
})

-- Node: run scripts, plain terminal
map({
  {
    "<leader>nr",
    function()
      Craftzdog.editor.run_npm_script()
    end,
    desc = "Run package.json script",
  },
  {
    "<leader>nn",
    function()
      Snacks.terminal.toggle(nil, { win = { position = "bottom", height = 0.35 } })
    end,
    desc = "Toggle terminal",
  },
  { "<Esc><Esc>", "<C-\\><C-n>", desc = "Terminal normal mode", mode = "t" },
})

-- package-info, only in package.json
vim.api.nvim_create_autocmd("BufEnter", {
  pattern = "package.json",
  callback = function(ev)
    map({
      {
        "<leader>ns",
        function()
          require("package-info").toggle()
        end,
        desc = "Toggle dependency versions",
        buffer = ev.buf,
      },
      {
        "<leader>nu",
        function()
          require("package-info").update()
        end,
        desc = "Update dependency",
        buffer = ev.buf,
      },
      {
        "<leader>nc",
        function()
          require("package-info").change_version()
        end,
        desc = "Change dependency version",
        buffer = ev.buf,
      },
      {
        "<leader>ni",
        function()
          require("package-info").install()
        end,
        desc = "Install new dependency",
        buffer = ev.buf,
      },
      {
        "<leader>nd",
        function()
          require("package-info").delete()
        end,
        desc = "Delete dependency",
        buffer = ev.buf,
      },
    })
  end,
})

-- MongoDB shell (set MONGODB_URI to pick a database, otherwise localhost)
map({
  {
    "<leader>nm",
    function()
      local cmd = { "mongosh" }
      if vim.env.MONGODB_URI and vim.env.MONGODB_URI ~= "" then
        cmd[#cmd + 1] = vim.env.MONGODB_URI
      end
      Snacks.terminal.toggle(cmd, { win = { position = "bottom", height = 0.35 } })
    end,
    desc = "Toggle mongosh",
  },
})

-- REST client (kulala), only in .http files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "http", "rest" },
  callback = function(ev)
    local kulala = function(fn)
      return function()
        require("kulala")[fn]()
      end
    end
    map({
      { "<leader>rs", kulala("run"), desc = "Send request", mode = { "n", "v" }, buffer = ev.buf },
      { "<leader>ra", kulala("run_all"), desc = "Send all requests", buffer = ev.buf },
      { "<leader>rr", kulala("replay"), desc = "Replay last request", buffer = ev.buf },
      { "<leader>rt", kulala("toggle_view"), desc = "Toggle body/headers view", buffer = ev.buf },
      { "<leader>re", kulala("set_selected_env"), desc = "Select environment", buffer = ev.buf },
      { "<leader>rc", kulala("copy"), desc = "Copy request as curl", buffer = ev.buf },
      { "<leader>rf", kulala("search"), desc = "Find request", buffer = ev.buf },
      { "]r", kulala("jump_next"), desc = "Next request", buffer = ev.buf },
      { "[r", kulala("jump_prev"), desc = "Previous request", buffer = ev.buf },
    })
  end,
})

-- Sessions
map({
  {
    "<leader>qs",
    function()
      require("persistence").load()
    end,
    desc = "Restore session (cwd)",
  },
  {
    "<leader>ql",
    function()
      require("persistence").load({ last = true })
    end,
    desc = "Restore last session",
  },
  {
    "<leader>qd",
    function()
      require("persistence").stop()
    end,
    desc = "Don't save this session",
  },
})

-- Harpoon
local harpoon = function()
  return require("harpoon")
end
map({
  {
    "<leader>ha",
    function()
      harpoon():list():add()
    end,
    desc = "Harpoon: add file",
  },
  {
    "<leader>hh",
    function()
      harpoon().ui:toggle_quick_menu(harpoon():list())
    end,
    desc = "Harpoon: menu",
  },
})
for i = 1, 4 do
  map({
    {
      "<leader>" .. i,
      function()
        harpoon():list():select(i)
      end,
      desc = "Harpoon: file " .. i,
    },
  })
end

-- Zen mode
map({
  {
    "<leader>z",
    function()
      Snacks.zen()
    end,
    desc = "Zen mode",
  },
})

-- Markdown preview, only in markdown files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "markdown.mdx" },
  callback = function(ev)
    map({ { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown preview", buffer = ev.buf } })
  end,
})

-- JSX text objects (queries live in after/queries)
map({
  { "aj", select("@jsx_element.outer"), desc = "Around JSX element", mode = { "x", "o" } },
  {
    "ij",
    function()
      Craftzdog.editor.select_jsx_inner()
    end,
    desc = "Inside JSX element",
    mode = { "x", "o" },
  },
  { "ax", select("@jsx_attribute.outer"), desc = "Around JSX attribute", mode = { "x", "o" } },
  { "ix", select("@jsx_attribute.inner"), desc = "Inside JSX attribute", mode = { "x", "o" } },
})

-- Search and replace (grug-far)
map({
  {
    "<leader>sr",
    function()
      require("grug-far").open()
    end,
    desc = "Search and replace (project)",
  },
  {
    "<leader>sw",
    function()
      require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } })
    end,
    desc = "Replace word under cursor (project)",
  },
  {
    "<leader>sr",
    function()
      require("grug-far").with_visual_selection()
    end,
    desc = "Replace selection (project)",
    mode = "x",
  },
  {
    "<leader>sf",
    function()
      require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
    end,
    desc = "Search and replace (current file)",
  },
})

-- GitHub (octo)
map({
  { "<leader>gp", "<cmd>Octo pr list<cr>", desc = "GitHub: pull requests" },
  { "<leader>gP", "<cmd>Octo pr create<cr>", desc = "GitHub: create pull request" },
  { "<leader>gi", "<cmd>Octo issue list<cr>", desc = "GitHub: issues" },
})
