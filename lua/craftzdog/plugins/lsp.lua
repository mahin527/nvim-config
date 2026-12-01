require("mason").setup()
require("mason-tool-installer").setup({
  ensure_installed = {
    "tree-sitter-cli",
    "lua-language-server",
    "prettier",
    "prettierd",
    "selene",
    "shellcheck",
    "shfmt",
    "stylua",
    "eslint-lsp",
    "oxlint",
    "oxfmt",
    "tailwindcss-language-server",
    "vtsls",
    "copilot-language-server",
    "js-debug-adapter",
    "css-lsp",
    "html-lsp",
    "json-lsp",
    "yaml-language-server",
    "emmet-language-server",
    "dockerfile-language-server",
    "docker-compose-language-service",
    "rust-analyzer",
  },
  auto_update = false,
  run_on_start = true,
})

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities({
    workspace = {
      fileOperations = {
        didRename = true,
        willRename = true,
      },
    },
  }),
})

vim.lsp.enable({
  "eslint",
  "oxlint",
  "lua_ls",
  "cssls",
  "vtsls",
  "tailwindcss",
  "html",
  "jsonls",
  "yamlls",
  "emmet_language_server",
  "dockerls",
  "docker_compose_language_service",
  "rust_analyzer",
})
