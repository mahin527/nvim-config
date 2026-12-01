local gh = function(x)
  return "https://github.com/" .. x
end

-- markdown-preview needs its node app installed after install/update
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local spec, kind = ev.data.spec, ev.data.kind
    if spec.name == "markdown-preview.nvim" and (kind == "install" or kind == "update") then
      vim.system({ "npm", "install" }, { cwd = ev.data.path .. "/app" }):wait()
    end
  end,
})

vim.pack.add({
  -- UI
  { src = gh("craftzdog/solarized-osaka.nvim") },
  { src = gh("nvim-mini/mini.icons") },
  { src = gh("folke/snacks.nvim") },
  { src = gh("nvim-lualine/lualine.nvim") },
  { src = gh("b0o/incline.nvim") },
  { src = gh("esmuellert/codediff.nvim") },
  { src = gh("rachartier/tiny-cmdline.nvim") },
  -- Util
  { src = gh("stevearc/oil.nvim") },
  { src = gh("zbirenbaum/copilot.lua") },
  -- Editor
  { src = gh("nvim-treesitter/nvim-treesitter") },
  { src = gh("mks-h/treesitter-autoinstall.nvim") },
  { src = gh("nvim-mini/mini.pairs") },
  { src = gh("craftzdog/mini.diff"), version = "feat/grouping" },
  { src = gh("saghen/blink.cmp"), version = vim.version.range("^1") },
  { src = gh("folke/todo-comments.nvim") },
  { src = gh("lewis6991/gitsigns.nvim") },
  { src = gh("linrongbin16/gitlinker.nvim") },
  { src = gh("brenoprata10/nvim-highlight-colors") },
  { src = gh("windwp/nvim-ts-autotag") },
  { src = gh("nvim-mini/mini.surround") },
  { src = gh("folke/flash.nvim") },
  { src = gh("folke/which-key.nvim") },
  { src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
  { src = gh("nvim-treesitter/nvim-treesitter-context") },
  { src = gh("b0o/SchemaStore.nvim") },
  { src = gh("stevearc/conform.nvim") },
  -- Dev tools
  { src = gh("mfussenegger/nvim-dap") },
  { src = gh("rcarriga/nvim-dap-ui") },
  { src = gh("theHamsta/nvim-dap-virtual-text") },
  { src = gh("nvim-neotest/nvim-nio") },
  { src = gh("nvim-lua/plenary.nvim") },
  { src = gh("nvim-neotest/neotest") },
  { src = gh("marilari88/neotest-vitest") },
  { src = gh("nvim-neotest/neotest-jest") },
  { src = gh("coder/claudecode.nvim") },
  -- kulala >= 6 needs the closed-source kulala-core binary; v5 is pure Lua + curl
  { src = gh("mistweaverco/kulala.nvim"), version = "v5.3.4" },
  { src = gh("MunifTanjim/nui.nvim") },
  { src = gh("pwntester/octo.nvim") },
  { src = gh("MagicDuck/grug-far.nvim") },
  { src = gh("vuki656/package-info.nvim") },
  -- Workflow
  { src = gh("rafamadriz/friendly-snippets") },
  { src = gh("folke/ts-comments.nvim") },
  { src = gh("folke/persistence.nvim") },
  { src = gh("ThePrimeagen/harpoon"), version = "harpoon2" },
  { src = gh("iamcco/markdown-preview.nvim") },
  { src = gh("rachartier/tiny-inline-diagnostic.nvim") },
  { src = gh("dmmulroy/ts-error-translator.nvim") },
  -- LSP
  { src = gh("neovim/nvim-lspconfig") },
  { src = gh("mason-org/mason.nvim") },
  { src = gh("WhoIsSethDaniel/mason-tool-installer.nvim") },
})

require("craftzdog.plugins.ui")
require("craftzdog.plugins.treesitter")
require("craftzdog.plugins.editor")
require("craftzdog.plugins.lsp")
require("craftzdog.plugins.util")
require("craftzdog.plugins.dev")

require("craftzdog.plugins.keymaps")
