-- A new, still-empty file is not a problem worth flagging (unicorn/no-empty-file)
local function drop_empty_file(diagnostics)
  return vim.tbl_filter(function(diagnostic)
    local code = type(diagnostic.code) == "table" and diagnostic.code.value or diagnostic.code
    local text = tostring(code or "") .. " " .. (diagnostic.message or "")
    return not text:find("no-empty-file", 1, true) and not text:find("Empty files are not allowed", 1, true)
  end, diagnostics)
end

---@type vim.lsp.Config
return {
  cmd = { "oxlint", "--lsp" },
  handlers = {
    -- push diagnostics
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      if result and result.diagnostics then
        result.diagnostics = drop_empty_file(result.diagnostics)
      end
      return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
    end,
    -- pull diagnostics (what oxlint uses)
    ["textDocument/diagnostic"] = function(err, result, ctx)
      if result and result.items then
        result.items = drop_empty_file(result.items)
      end
      return vim.lsp.handlers["textDocument/diagnostic"](err, result, ctx)
    end,
  },
}
