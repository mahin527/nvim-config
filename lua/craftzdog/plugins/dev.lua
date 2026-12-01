-- Debugging
local dap = require("dap")
local dapui = require("dapui")

dapui.setup()
require("nvim-dap-virtual-text").setup()

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "CursorLine" })

dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

-- js-debug-adapter (installed by Mason) handles both Node and Chrome
for _, adapter in ipairs({ "pwa-node", "pwa-chrome" }) do
  dap.adapters[adapter] = {
    type = "server",
    host = "localhost",
    port = "${port}",
    executable = {
      command = "js-debug-adapter",
      args = { "${port}" },
    },
  }
end

local js_configurations = {
  {
    type = "pwa-node",
    request = "launch",
    name = "Node: launch current file",
    program = "${file}",
    cwd = "${workspaceFolder}",
  },
  {
    type = "pwa-node",
    request = "attach",
    name = "Node: attach to process",
    processId = require("dap.utils").pick_process,
    cwd = "${workspaceFolder}",
  },
  {
    type = "pwa-node",
    request = "attach",
    name = "Node: attach to port 9229 (node --inspect)",
    port = 9229,
    cwd = "${workspaceFolder}",
  },
  {
    type = "pwa-chrome",
    request = "launch",
    name = "Chrome: Vite (localhost:5173)",
    url = "http://localhost:5173",
    webRoot = "${workspaceFolder}",
  },
  {
    type = "pwa-chrome",
    request = "launch",
    name = "Chrome: localhost:3000",
    url = "http://localhost:3000",
    webRoot = "${workspaceFolder}",
  },
}
for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
  dap.configurations[ft] = js_configurations
end

-- Testing
local lib = require("neotest.lib")

-- Only treat a project as Jest when package.json mentions jest (vitest projects stay vitest-only)
local jest = require("neotest-jest")({})
jest.root = function(path)
  local root = lib.files.match_root_pattern("package.json")(path)
  if not root then
    return nil
  end
  local ok, content = pcall(lib.files.read, root .. "/package.json")
  if ok and content:find('"jest"', 1, true) then
    return root
  end
end

require("neotest").setup({
  adapters = {
    require("neotest-vitest")({}),
    jest,
  },
  status = { virtual_text = true },
  output = { open_on_run = false },
  quickfix = { open = false },
})

-- Claude Code
require("claudecode").setup({
  terminal = {
    provider = "snacks",
    split_side = "right",
    split_width_percentage = 0.35,
  },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "oil",
  callback = function(ev)
    vim.keymap.set("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", {
      buffer = ev.buf,
      desc = "Add file to Claude",
    })
  end,
})

-- Dependency versions in package.json
require("package-info").setup({
  hide_up_to_date = true,
})

-- REST client (.http files)
require("kulala").setup({
  global_keymaps = false,
})

-- Project-wide search and replace
require("grug-far").setup({})

-- GitHub PRs and issues (needs `gh auth login`)
require("octo").setup({
  picker = "snacks",
})
