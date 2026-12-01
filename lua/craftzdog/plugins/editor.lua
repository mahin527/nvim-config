-- Completion
---@module 'blink.cmp'
---@type blink.cmp.Config
require("blink.cmp").setup({
  snippets = {
    preset = "default",
  },
  completion = {
    accept = {
      auto_brackets = {
        enabled = true,
      },
    },
    menu = {
      border = "none",
      draw = {
        treesitter = { "lsp" },
      },
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
    ghost_text = {
      enabled = false,
    },
  },

  cmdline = {
    enabled = true,
    keymap = {
      preset = "cmdline",
      ["<Right>"] = false,
      ["<Left>"] = false,
    },
    completion = {
      list = { selection = { preselect = false } },
      menu = {
        auto_show = function()
          return vim.fn.getcmdtype() == ":"
        end,
      },
      ghost_text = { enabled = true },
    },
  },

  keymap = {
    preset = "enter",
    ["<C-y>"] = { "select_and_accept" },
  },

  appearance = {
    kind_icons = Craftzdog.icons.kinds,
  },
})

require("mini.pairs").setup({
  modes = { insert = true, command = true, terminal = false },
})

require("mini.diff").setup({
  view = {
    overlay_style = "hunk",
  },
  mappings = {
    goto_next = "]c",
    goto_prev = "[c",
  },
})

-- Surround: sa/sd/sr (sf/sh disabled, they clash with oil float and window moves)
require("mini.surround").setup({
  mappings = {
    add = "sa",
    delete = "sd",
    replace = "sr",
    find = "",
    find_left = "",
    highlight = "",
    update_n_lines = "",
  },
})

-- JSX/HTML tag auto close and rename
require("nvim-ts-autotag").setup()

-- Motions
require("flash").setup({
  modes = { search = { enabled = false }, char = { enabled = false } },
})

-- Treesitter text objects and sticky context
require("nvim-treesitter-textobjects").setup({
  select = { lookahead = true },
})
require("treesitter-context").setup({ max_lines = 3 })

-- Keymap hints
require("which-key").setup({
  delay = 400,
  spec = {
    { "<leader>c", group = "code" },
    { "<leader>g", group = "git" },
    { "<leader>y", group = "yank" },
    { "<leader>b", group = "buffer" },
    { "<leader>o", group = "file operations" },
    { "<leader>x", group = "debug" },
    { "<leader>t", group = "test" },
    { "<leader>n", group = "node" },
    { "<leader>r", group = "rest" },
    { "<leader>h", group = "harpoon" },
    { "<leader>q", group = "session" },
    { "<leader>s", group = "search/replace" },
    { "<leader>m", group = "markdown" },
    { "<leader>a", group = "ai (claude)" },
  },
})

-- Correct comment syntax inside JSX and embedded languages
require("ts-comments").setup()

-- Git integration
require("gitsigns").setup()

-- Comments
require("todo-comments").setup()

-- Formatting
local oxfmtFormatter = { "oxfmt", "prettierd", "prettier", stop_after_first = true }
require("conform").setup({
  default_format_opts = {
    timeout_ms = 3000,
    async = false,
    quiet = false,
    lsp_format = "fallback",
  },
  formatters_by_ft = {
    javascript = oxfmtFormatter,
    typescript = oxfmtFormatter,
    javascriptreact = oxfmtFormatter,
    typescriptreact = oxfmtFormatter,
    json = oxfmtFormatter,
    css = oxfmtFormatter,
    html = oxfmtFormatter,
    markdown = oxfmtFormatter,
    yaml = oxfmtFormatter,
    less = oxfmtFormatter,
    scss = oxfmtFormatter,
    ["markdown.mdx"] = oxfmtFormatter,
    lua = { "stylua" },
    sh = { "shfmt" },
    fish = { "fish_indent" },
  },
  formatters = {
    oxfmt = {
      require_cwd = true,
    },
  },
  format_on_save = function(bufnr)
    if vim.b[bufnr].disable_autoformat then
      return
    end
    Craftzdog.editor.eslint_fix_all(bufnr)
    return {
      timeout_ms = 500,
      lsp_fallback = true,
    }
  end,
})

-- Colors
vim.lsp.document_color.enable(false)
require("nvim-highlight-colors").setup({
  render = "background",
  enable_hex = true,
  enable_short_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_hsl_without_function = true,
  enable_ansi = true,
  enable_var_usage = true,
  enable_tailwind = false,
})
