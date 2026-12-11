---@class utils.editor
local M = {}

-- Root detection markers
local root_patterns = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

--- Get the current working directory
---@return string
local function get_cwd()
  return vim.uv.cwd() or vim.fn.getcwd()
end

--- Normalize a path (resolve symlinks, ensure consistent format)
---@param path string
---@return string
local function normalize(path)
  if path:sub(1, 1) == "~" then
    path = vim.fn.expand(path)
  end
  path = vim.uv.fs_realpath(path) or path
  return (path:gsub("/$", ""))
end

--- Find the project root directory
---@return string
local function get_root()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    path = get_cwd()
  end
  path = vim.fs.dirname(path)

  local root = vim.fs.find(root_patterns, { path = path, upward = true })[1]
  if root then
    return normalize(vim.fs.dirname(root))
  end

  return normalize(get_cwd())
end

--- Check if a file exists
---@param filepath string
---@return boolean
local function file_exists(filepath)
  local stat = vim.uv.fs_stat(filepath)
  return stat ~= nil and stat.type == "file"
end

--- Open package.json in a floating window with 80% width and height
function M.open_package_json()
  local root = get_root()
  local package_json = root .. "/package.json"

  if not file_exists(package_json) then
    vim.notify("package.json not found in project root: " .. root, vim.log.levels.WARN)
    return
  end

  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.8)
  local col = math.floor((vim.o.columns - width) / 2)
  local row = math.floor((vim.o.lines - height) / 2)

  local buf = vim.fn.bufadd(package_json)
  vim.fn.bufload(buf)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = col,
    row = row,
    style = "minimal",
    border = "rounded",
    title = " package.json ",
    title_pos = "center",
  })

  vim.wo[win].winblend = 0
  vim.wo[win].cursorline = true

  vim.keymap.set("n", "q", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf, silent = true })
  vim.keymap.set("n", "<Esc>", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf, silent = true })
end

--- Copy selected lines as a Markdown codeblock with filename and line number
function M.copy_as_codeblock()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

  local filepath = vim.api.nvim_buf_get_name(0)
  if filepath == "" then
    vim.notify("Buffer has no file name", vim.log.levels.WARN)
    return
  end

  local root = get_root()
  local relative = filepath:sub(#root + 2)
  local ft_to_lang = {
    typescriptreact = "tsx",
    javascriptreact = "jsx",
    typescript = "ts",
    javascript = "js",
  }
  local lang = ft_to_lang[vim.bo.filetype] or vim.bo.filetype

  local result = {}
  table.insert(result, "```" .. lang .. ' filename="' .. relative .. '" line=' .. start_line)
  for _, line in ipairs(lines) do
    table.insert(result, line)
  end
  table.insert(result, "```")

  local text = table.concat(result, "\n")
  vim.fn.setreg("+", text)
  vim.notify("Copied " .. #lines .. " lines as codeblock", vim.log.levels.INFO)
end

--- Delete every hidden, listed buffer, keeping buffers with unsaved changes.
function M.delete_hidden_buffers()
  local visible_bufs = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    visible_bufs[vim.api.nvim_win_get_buf(win)] = true
  end

  local deleted = 0
  local skipped = 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and not visible_bufs[buf] then
      if vim.bo[buf].modified then
        skipped = skipped + 1
      else
        vim.api.nvim_buf_delete(buf, {})
        deleted = deleted + 1
      end
    end
  end

  local msg = "Deleted " .. deleted .. " hidden buffer" .. (deleted == 1 and "" or "s")
  if skipped > 0 then
    msg = msg .. " (" .. skipped .. " skipped, unsaved changes)"
  end
  vim.notify(msg, vim.log.levels.INFO)
end

--- Enable or disable the current buffer's formatter
function M.toggle_formatter()
  local bufnr = vim.api.nvim_get_current_buf()
  local disabled = vim.b[bufnr].disable_autoformat

  if disabled then
    vim.b[bufnr].disable_autoformat = false
    vim.notify("Formatter enabled for this buffer", vim.log.levels.INFO)
  else
    vim.b[bufnr].disable_autoformat = true
    vim.notify("Formatter disabled for this buffer", vim.log.levels.WARN)
  end
end

function M.yank_relative_path_with_line()
  local path = vim.fn.expand("%:.") .. "#L" .. vim.fn.line(".")
  vim.fn.setreg("+", path)
  vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

function M.yank_absolute_path_with_line()
  local path = vim.fn.expand("%:p") .. "#L" .. vim.fn.line(".")
  vim.fn.setreg("+", path)
  vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

--- Apply all auto-fixable ESLint problems in a buffer (no-op without an eslint client)
---@param bufnr integer
function M.eslint_fix_all(bufnr)
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "eslint" })[1]
  if not client then
    return
  end
  client:request_sync("workspace/executeCommand", {
    command = "eslint.applyAllFixes",
    arguments = {
      {
        uri = vim.uri_from_bufnr(bufnr),
        version = vim.lsp.util.buf_versions[bufnr],
      },
    },
  }, 2000, bufnr)
end

--- Pick a package.json script and run it in a bottom terminal (uses the lockfile's package manager)
function M.run_npm_script()
  local root = get_root()
  local ok, pkg = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(root .. "/package.json"), "\n"))
  end)
  if not ok or type(pkg.scripts) ~= "table" then
    vim.notify("No package.json scripts found in " .. root, vim.log.levels.WARN)
    return
  end

  local runner = "npm"
  if file_exists(root .. "/pnpm-lock.yaml") then
    runner = "pnpm"
  elseif file_exists(root .. "/yarn.lock") then
    runner = "yarn"
  elseif file_exists(root .. "/bun.lockb") or file_exists(root .. "/bun.lock") then
    runner = "bun"
  end

  local names = vim.tbl_keys(pkg.scripts)
  table.sort(names)
  vim.ui.select(names, {
    prompt = "Run script (" .. runner .. ")",
    format_item = function(name)
      return name .. "  →  " .. pkg.scripts[name]
    end,
  }, function(name)
    if not name then
      return
    end
    Snacks.terminal.toggle({ runner, "run", name }, {
      cwd = root,
      win = { position = "bottom", height = 0.35 },
    })
  end)
end

--- Select the content between the tags of the nearest enclosing JSX element
function M.select_jsx_inner()
  local node = vim.treesitter.get_node()
  while node and node:type() ~= "jsx_element" do
    node = node:parent()
  end
  if not node then
    return
  end
  local open = node:field("open_tag")[1]
  local close = node:field("close_tag")[1]
  if not open or not close then
    return
  end
  local _, _, srow, scol = open:range()
  local erow, ecol = close:range()
  -- end is exclusive: step back one character, crossing a line break if needed
  if ecol > 0 then
    ecol = ecol - 1
  elseif erow > srow then
    erow = erow - 1
    ecol = math.max(#vim.api.nvim_buf_get_lines(0, erow, erow + 1, false)[1] - 1, 0)
  else
    return
  end
  if erow < srow or (erow == srow and ecol < scol) then
    return
  end
  vim.cmd("normal! \27")
  vim.api.nvim_win_set_cursor(0, { srow + 1, scol })
  vim.cmd("normal! v")
  vim.api.nvim_win_set_cursor(0, { erow + 1, ecol })
end

--- Directory of the current file (falls back to the cwd)
---@return string
local function current_dir()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return get_cwd()
  end
  return vim.fs.dirname(name)
end

--- Create a file or folder (a trailing "/" makes a folder) and open it
---@param base string directory the typed name is relative to
function M.new_file(base)
  vim.ui.input({ prompt = "New file (end with / for a folder): ", default = "", completion = "file" }, function(input)
    if not input or input == "" then
      return
    end
    local path = vim.fs.normalize(base .. "/" .. input)
    if input:sub(-1) == "/" then
      vim.fn.mkdir(path, "p")
      vim.notify("Created folder " .. vim.fn.fnamemodify(path, ":~:."))
      return
    end
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    vim.cmd.edit(vim.fn.fnameescape(path))
  end)
end

function M.new_file_here()
  M.new_file(current_dir())
end

function M.new_file_root()
  M.new_file(get_cwd())
end

--- Delete the current file (to the trash when `gio` exists) and close its buffer
function M.delete_file()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.fn.filereadable(path) == 0 then
    vim.notify("The current buffer is not a file on disk", vim.log.levels.WARN)
    return
  end
  local short = vim.fn.fnamemodify(path, ":~:.")
  if vim.fn.confirm("Delete " .. short .. "?", "&Yes\n&No", 2) ~= 1 then
    return
  end
  local ok
  if vim.fn.executable("gio") == 1 then
    ok = vim.system({ "gio", "trash", path }):wait().code == 0
  else
    ok = os.remove(path) ~= nil
  end
  if not ok then
    vim.notify("Could not delete " .. short, vim.log.levels.ERROR)
    return
  end
  Snacks.bufdelete()
  vim.notify("Deleted " .. short)
end

--- Copy the current file next to the original under a new name
function M.duplicate_file()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.fn.filereadable(path) == 0 then
    vim.notify("The current buffer is not a file on disk", vim.log.levels.WARN)
    return
  end
  vim.ui.input({ prompt = "Duplicate as: ", default = path }, function(input)
    if not input or input == "" or input == path then
      return
    end
    vim.fn.mkdir(vim.fs.dirname(input), "p")
    local ok, err = vim.uv.fs_copyfile(path, input)
    if not ok then
      vim.notify("Copy failed: " .. tostring(err), vim.log.levels.ERROR)
      return
    end
    vim.cmd.edit(vim.fn.fnameescape(input))
  end)
end

--- Yank the file name (and variants) into the system clipboard
---@param modifier string ":t" file name, ":t:r" name without extension, ":h" directory
function M.yank_name(modifier)
  local text = vim.fn.expand("%" .. modifier)
  vim.fn.setreg("+", text)
  vim.notify("Yanked " .. text)
end

--- Save the file buffer silently.
--- ui2 can leave focus in a pager/message window (buftype set), where :w fails with E382.
--- In that case save the file buffer in the previous (or any) normal window instead.
function M.save()
  local function is_file_win(win)
    local b = vim.api.nvim_win_get_buf(win)
    return vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= ""
  end
  local win = vim.api.nvim_get_current_win()
  if not is_file_win(win) then
    local prev = vim.fn.win_getid(vim.fn.winnr("#"))
    if prev ~= 0 and is_file_win(prev) then
      win = prev
    else
      win = nil
      for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if is_file_win(w) then
          win = w
          break
        end
      end
    end
    if not win then
      return
    end
    vim.api.nvim_set_current_win(win)
  end
  vim.cmd("silent write")
end

return M
