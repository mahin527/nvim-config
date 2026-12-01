local icons = Craftzdog.icons
local lualine_utils = require("craftzdog.utils.lualine")
local lazygit_utils = require("craftzdog.utils.lazygit")

require("solarized-osaka").setup({
  style = "vivid",
  transparent = true,
})
vim.cmd.colorscheme("solarized-osaka")

-- Transparent statusline background: only the coloured blocks (mode, position...) are drawn. In a
-- fullscreen terminal the window height is rarely a multiple of the row height, so a few spare
-- pixels show under the last row; with no bar edge there they just look like background.
for _, group in ipairs({ "StatusLine", "StatusLineNC" }) do
  vim.api.nvim_set_hl(
    0,
    group,
    vim.tbl_extend("force", vim.api.nvim_get_hl(0, { name = group, link = false }), { bg = "NONE" })
  )
end

require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

require("craftzdog.utils.tabline").setup()
vim.o.showtabline = 1
vim.o.tabline = "%!v:lua.require('craftzdog.utils.tabline').render()"

require("snacks").setup({
  indent = { enabled = true },
  scroll = { enabled = false },
  notifier = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  explorer = { enabled = true, replace_netrw = true },
  picker = {
    enabled = true,
    sources = {
      explorer = {
        hidden = true,
        layout = { preset = "sidebar", preview = false, layout = { width = 36 } },
      },
      files = { hidden = true },
      grep = { hidden = true },
    },
    layouts = {
      default = { layout = { width = 0.9, height = 0.9 } },
    },
  },
  lazygit = {
    enabled = true,
    configure = true,
    config = {
      os = {
        edit = lazygit_utils.edit_command(),
        editAtLine = lazygit_utils.edit_command({ at_line = true }),
      },
    },
    theme = {
      activeBorderColor = { fg = "WarningMsg", bold = true },
    },
  },
})

require("tiny-cmdline").setup({
  position = {
    y = "20%",
  },
})

local lualine_theme = require("lualine.themes.auto")
for _, mode in pairs(lualine_theme) do
  if type(mode) == "table" and mode.c then
    mode.c.bg = "None"
  end
end

require("lualine").setup({
  options = {
    theme = lualine_theme,
    globalstatus = true,
    refresh = {
      events = {
        "WinEnter",
        "BufEnter",
        "BufWritePost",
        "SessionLoadPost",
        "FileChangedShellPost",
        "VimResized",
        "Filetype",
        "CursorMoved",
        "CursorMovedI",
        "ModeChanged",
        "RecordingEnter",
        "RecordingLeave",
      },
    },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      lualine_utils.root_dir(),
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      {
        lualine_utils.pretty_path({
          length = 0,
          relative = "cwd",
          modified_hl = "MatchParen",
          directory_hl = "",
          filename_hl = "Bold",
          modified_sign = "",
          readonly_icon = " 󰌾 ",
        }),
      },
    },
    lualine_x = {
      lualine_utils.macro_recording(),
      {
        "diagnostics",
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warn,
          info = icons.diagnostics.Info,
          hint = icons.diagnostics.Hint,
        },
      },
      {
        "diff",
        symbols = {
          added = icons.git.added,
          modified = icons.git.modified,
          removed = icons.git.removed,
        },
        source = function()
          local gitsigns = vim.b.gitsigns_status_dict
          if gitsigns then
            return {
              added = gitsigns.added,
              modified = gitsigns.changed,
              removed = gitsigns.removed,
            }
          end
        end,
      },
    },
    lualine_y = {
      { "progress", separator = " ", padding = { left = 1, right = 1 } },
    },
    lualine_z = {
      { "location", padding = { left = 1, right = 1 } },
    },
  },
})

require("incline").setup({
  window = {
    margin = { vertical = 0, horizontal = 1 },
    zindex = 10,
  },
  hide = {
    cursorline = "smart",
  },
  render = function(props)
    local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
    if vim.bo[props.buf].modified then
      filename = "[+] " .. filename
    end

    local icon, hl = MiniIcons.get("file", filename)
    return { { icon, group = hl }, { " " }, { filename } }
  end,
})

require("codediff").setup({
  explorer = {
    width = 50,
    auto_open_on_cursor = true,
    view_mode = "tree",
    line_stats = {
      enabled = true,
    },
  },
  diff = {
    compact = true,
    compact_context_lines = 8,
    compact_sync_folds = true,
  },
  keymaps = {
    view = {},
  },
})

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  virtual_text = false, -- rendered by tiny-inline-diagnostic
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
      [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
      [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
      [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
    },
  },
})

require("tiny-inline-diagnostic").setup({
  preset = "modern",
  options = {
    show_source = { enabled = true, if_many = true },
    multilines = { enabled = true },
  },
})

-- Plain-English TypeScript errors
require("ts-error-translator").setup()
