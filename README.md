# nvim-config

A Neovim 0.12 setup for **MERN / TypeScript development**, built on the new built-ins (`vim.pack`, `vim.lsp.enable`, ui2) instead of a distro. It started from the setup in [Effective Neovim Setup for Agentic Coding](https://www.devas.life/effective-neovim-setup-for-agentic-coding-towards-2027/) and grew from there with debugging, testing, an HTTP client, Claude Code integration and more.

- **Leader key:** `Space`
- **Local leader:** `Space`
- **Mouse:** off (keyboard only)

> Press `<leader>` and wait a moment: **which-key** shows every available shortcut.

---

## Contents

- [Requirements](#requirements)
- [Install](#install)
- [Shortcuts](#shortcuts)
  - [Basics](#basics)
  - [Windows and tabs](#windows-and-tabs)
  - [File explorer sidebar](#file-explorer-sidebar)
  - [File operations](#file-operations)
  - [Find and navigate](#find-and-navigate)
  - [Code (LSP)](#code-lsp)
  - [Selecting and copying text](#selecting-and-copying-text)
  - [Editing and text objects](#editing-and-text-objects)
  - [Search and replace](#search-and-replace)
  - [Git](#git)
  - [Debugging](#debugging)
  - [Testing](#testing)
  - [Node and terminal](#node-and-terminal)
  - [REST client](#rest-client)
  - [Claude Code](#claude-code)
  - [Workflow](#workflow)
  - [Insert mode](#insert-mode)
  - [Snippets](#snippets)
  - [Commands](#commands)
- [Plugins](#plugins)
- [Language servers and formatters](#language-servers-and-formatters)
- [Layout](#layout)

---

## Requirements

| Tool | Why |
|---|---|
| Neovim **0.12+** | `vim.pack`, `vim.lsp.enable`, ui2 |
| `git` | `vim.pack` clones plugins |
| `node` + `npm` | Mason installs most language servers with npm |
| C compiler + `tree-sitter` CLI | builds Treesitter parsers |
| `ripgrep` + `fd` | file finder and live grep |
| `lazygit` + `git-delta` | git UI and diff rendering |
| `curl`, `tar` | parser and plugin binary downloads |
| `mongosh` (optional) | `<leader>nm` MongoDB shell |
| `claude` (optional) | Claude Code integration |
| A [Nerd Font](https://www.nerdfonts.com/) | icons |

## Install

```sh
git clone git@github.com:mahin527/nvim-config.git ~/.config/nvim
nvim
```

On the first start `vim.pack` asks to install the plugins (confirm), and Mason installs the language servers and formatters in the background. Restart Neovim once everything has finished.

---

## Shortcuts

Notation: `<leader>` = `Space`, `<C-x>` = Ctrl+x, `<M-x>` = Alt+x, `<S-x>` = Shift+x, `<CR>` = Enter.
Mode column: **n** normal, **i** insert, **v/x** visual, **o** operator-pending, **t** terminal.

### Basics

| Keys | Mode | Action |
|---|---|---|
| `x` | n | Delete character without touching the yank register |
| `<leader>d` | n, v | Delete without yanking |
| `<leader>c` | n, v | Change without yanking |
| `<leader>p` | n | Paste the last yank (ignores deleted text) |
| `dw` | n | Delete word backwards |
| `+` / `-` | n | Increment / decrement number |
| `<C-a>` | n | Select all |
| `<leader>o` / `<leader>O` | n | New line below / above without continuing a comment |
| `<C-m>` | n | Jump forward in the jump list (`<C-i>` is Tab) |
| `<leader>bd` | n | Close all hidden buffers |
| `<leader>f` | n, x | Format now |

### Windows and tabs

| Keys | Mode | Action |
|---|---|---|
| `ss` | n | Horizontal split |
| `sv` | n | Vertical split |
| `sh` `sj` `sk` `sl` | n | Move to the window left / down / up / right |
| `te` | n | New tab |
| `<Tab>` / `<S-Tab>` | n | Next / previous tab |

### File explorer sidebar

`nvim .` (or `nvim some/folder`) opens a VS Code style tree on the left and leaves the rest of the screen for your files. The tree follows the file you are editing and shows hidden files.

| Keys | Mode | Action |
|---|---|---|
| `<leader>e` | n | Sidebar: open it, jump into it when it is open, close it when you are inside it |
| `<leader>E` | n | Jump to the sidebar with the current file selected |
| `sh` / `sl` | n | Move to the window on the left (sidebar) / right (editor) |
| `sf` | n | Floating explorer (oil) where you rename and move files by editing text |

One `:q` in your last file window quits Neovim even with the sidebar open (it refuses, as usual, when there are unsaved changes).

Inside the sidebar:

| Keys | Action |
|---|---|
| `l` or `<CR>` | Open file / expand folder |
| `h` | Collapse folder |
| `Z` | Collapse all folders |
| `<BS>` | Go up one directory |
| `.` | Focus the folder under the cursor |
| `a` | Add a file (end the name with `/` for a folder) |
| `r` | Rename |
| `d` | Delete (goes to the trash) |
| `c` / `m` | Copy / move |
| `y` / `p` | Yank / paste |
| `H` | Show / hide dotfiles |
| `I` | Show / hide git-ignored files |
| `P` | Toggle preview |
| `o` | Open with the system application |
| `u` | Refresh |
| `]g` / `[g` | Next / previous git change |
| `]d` / `[d` | Next / previous diagnostic |
| `<C-c>` | Change the working directory to this folder |
| `<leader>/` | Grep inside this folder |
| `sl` | Back to the editor (`<C-w>l` also works) |
| `q` | Close the sidebar |


| Keys | Mode | Action |
|---|---|---|
| `;f` | n | Find files (includes hidden) |
| `;r` | n | Live grep (includes hidden) |
| `;;` | n | Resume last picker |
| `\\` | n | Open buffers (jumps to an existing window) |
| `;e` | n | Diagnostics |
| `;n` | n | Notification history |
| `;h` | n | Git hunks |
| `;c` | n | LSP incoming calls |
| `sf` | n | File explorer (oil) as a floating window with preview |
| `h` / `q` | n | In oil: parent directory / close |
| `]]` / `[[` | n, t | Next / previous occurrence of the word under the cursor |
| `gs` | n, x, o | Flash: jump to any visible location |
| `gS` | n, x, o | Flash: select a Treesitter node |
| `<leader>j` | n | Open the project's `package.json` in a floating window |
| `<leader>z` | n | Zen mode |
| `<leader>yf` | n | Yank relative path with line (`src/app.ts#L12`) |
| `<leader>yp` | n | Yank absolute path with line |

### Code (LSP)

| Keys | Mode | Action |
|---|---|---|
| `gd` | n | Go to definition |
| `gD` | n | Go to declaration |
| `gy` | n | Go to type definition |
| `gr` | n | References |
| `gI` | n | Go to source definition (TypeScript) / implementation |
| `K` | n | Hover documentation |
| `gK` | n | Signature help |
| `<C-k>` | i | Signature help |
| `<C-j>` | n | Next diagnostic (with float) |
| `<leader>ca` | n, x | Code action |
| `<leader>cr` | n | Rename symbol |
| `<leader>cR` | n | Rename file (updates imports) |
| `<leader>co` | n | Organize imports |
| `<leader>cu` | n | Remove unused imports |
| `<leader>cM` | n | Add missing imports |
| `<leader>cl` | n | LSP info |

### Selecting and copying text

The mouse is off, so selecting is done with Visual mode. Press `Esc` first to be in Normal mode.

| Keys | Action |
|---|---|
| `v` | Start selecting characters (extend with `h` `j` `k` `l`) |
| `V` | Start selecting whole lines (extend with `j` / `k`) |
| `<C-v>` | Start selecting a rectangular block |
| `<C-a>` | Select the whole file |
| `Esc` | Cancel the selection |

Select in one go by adding a text object after `v`:

| Keys | Selects |
|---|---|
| `viw` / `vaw` | The word under the cursor (without / with the space after it) |
| `vip` / `vap` | The paragraph |
| `vi"` / `va"` | Inside / including a pair of quotes (also `'`, `` ` ``) |
| `vi(` / `va(` | Inside / including parentheses (also `[`, `{`, `<`) |
| `vit` / `vat` | Inside / including an HTML tag pair |
| `vif` / `vaf` | Inside / around a function |
| `vaj` / `vij` | A JSX element / its content |
| `vix` / `vax` | A JSX attribute value / the whole attribute |
| `gS` | Grow the selection one Treesitter node at a time (press again to widen) |

What to do with a selection:

| Keys | Action |
|---|---|
| `y` | Copy (goes to the system clipboard too) |
| `d` | Cut |
| `<leader>d` | Delete without overwriting what you copied |
| `c` | Delete and start typing |
| `<` / `>` | Indent left / right |
| `gc` | Comment / uncomment |
| `p` | Paste over the selection |
| `<leader>cc` | Copy as a Markdown code block with file and line |
| `<leader>as` | Send to Claude Code |

Without selecting first: `yy` copy a line, `yiw` copy a word, `ciw` change a word, `dd` cut a line, `p` paste after the cursor, `P` before it.

### Editing and text objects

| Keys | Mode | Action |
|---|---|---|
| `sa{motion}{char}` | n, x | Surround: add (`saiw"` wraps the word in quotes) |
| `sd{char}` | n | Surround: delete |
| `sr{old}{new}` | n | Surround: replace |
| `af` / `if` | x, o | Around / inside function |
| `ac` / `ic` | x, o | Around / inside class |
| `aa` / `ia` | x, o | Around / inside argument |
| `aj` / `ij` | x, o | Around / inside JSX element |
| `ax` / `ix` | x, o | Around / inside JSX attribute (`ix` = its value) |

Examples: `daf` delete a function, `cia` change an argument, `vaj` select a JSX element, `dij` empty an element, `cix` change an attribute value.

### Search and replace

Project-wide, with a live preview (grug-far). Its buffer shows the available keys in the header.

| Keys | Mode | Action |
|---|---|---|
| `<leader>sr` | n | Search and replace in the project |
| `<leader>sr` | x | Replace the selected text in the project |
| `<leader>sw` | n | Replace the word under the cursor in the project |
| `<leader>sf` | n | Search and replace in the current file |

### Git

| Keys | Mode | Action |
|---|---|---|
| `;g` | n | Lazygit (press `e` on a file to open it in the current window) |
| `<leader>gb` | n | Blame current line |
| `<leader>gB` | n | Blame buffer |
| `<leader>go` | n | Open the file as of the commit that last touched the line |
| `<leader>gs` | n | Stage buffer (or unstage if nothing is left to stage) |
| `<leader>gh` | n | Stage / unstage hunk |
| `<leader>gd` | n | Toggle inline diff overlay |
| `]c` / `[c` | n | Next / previous hunk |
| `<leader>dv` | n | Toggle side-by-side diff view (CodeDiff) |
| `<leader>dh` | n | File history of the current file |
| `<leader>dH` | n | Repository history |
| `<leader>gp` | n | GitHub: pull requests (octo) |
| `<leader>gP` | n | GitHub: create a pull request |
| `<leader>gi` | n | GitHub: issues |

Inside an Octo buffer use `:Octo` commands for review, comments and checkout (needs `gh auth login`).

### Debugging

| Keys | Mode | Action |
|---|---|---|
| `<F5>` or `<leader>xc` | n | Start / continue |
| `<F9>` or `<leader>xb` | n | Toggle breakpoint |
| `<F10>` | n | Step over |
| `<F11>` | n | Step into |
| `<F12>` | n | Step out |
| `<leader>xB` | n | Conditional breakpoint |
| `<leader>xr` | n | Run last session |
| `<leader>xt` | n | Terminate |
| `<leader>xu` | n | Toggle debug UI |
| `<leader>xe` | n, x | Evaluate expression / selection |

Launch profiles: Node (current file, attach to process, attach to port `9229`) and Chrome (Vite on `5173`, or port `3000`). The debug UI opens and closes automatically with the session.

### Testing

Vitest and Jest (Jest only when `package.json` mentions it).

| Keys | Mode | Action |
|---|---|---|
| `<leader>tn` | n | Run nearest test |
| `<leader>tf` | n | Run tests in the file |
| `<leader>tl` | n | Run last test |
| `<leader>td` | n | Debug nearest test |
| `<leader>tw` | n | Watch tests in the file |
| `<leader>tS` | n | Stop |
| `<leader>ts` | n | Toggle summary |
| `<leader>to` | n | Show test output |
| `<leader>tO` | n | Toggle output panel |

### Node and terminal

| Keys | Mode | Action |
|---|---|---|
| `<leader>nr` | n | Pick a `package.json` script and run it in a bottom terminal (npm / pnpm / yarn / bun, detected from the lockfile) |
| `<leader>nn` | n | Toggle a plain terminal |
| `<leader>nm` | n | Toggle `mongosh` (uses `$MONGODB_URI` if set) |
| `<Esc><Esc>` | t | Leave terminal mode |

Only inside `package.json`:

| Keys | Action |
|---|---|
| `<leader>ns` | Show / hide latest dependency versions |
| `<leader>nu` | Update dependency |
| `<leader>nc` | Change dependency version |
| `<leader>ni` | Install new dependency |
| `<leader>nd` | Delete dependency |

### REST client

Only inside `.http` files ([kulala](https://github.com/mistweaverco/kulala.nvim), pinned to `v5.3.4`: newer releases need a closed-source `kulala-core` binary, v5 is plain Lua + `curl`).

| Keys | Mode | Action |
|---|---|---|
| `<leader>rs` | n, v | Send request |
| `<leader>ra` | n | Send all requests |
| `<leader>rr` | n | Replay last request |
| `<leader>rt` | n | Toggle body / headers view |
| `<leader>re` | n | Select environment |
| `<leader>rc` | n | Copy request as `curl` |
| `<leader>rf` | n | Find request |
| `]r` / `[r` | n | Next / previous request |

### Claude Code

| Keys | Mode | Action |
|---|---|---|
| `<leader>ac` | n | Toggle Claude Code (right-hand terminal) |
| `<leader>af` | n | Focus Claude Code |
| `<leader>ar` | n | Resume a session |
| `<leader>aC` | n | Continue the last session |
| `<leader>ab` | n | Add the current buffer |
| `<leader>as` | v | Send the selection |
| `<leader>as` | n | In oil: add the file under the cursor |
| `<leader>aa` / `<leader>ad` | n | Accept / deny Claude's diff |
| `<leader>cc` | v | Copy selection as a Markdown code block with file and line |

Buffers that Claude changes on disk reload automatically.

### Workflow

| Keys | Mode | Action |
|---|---|---|
| `<leader>qs` | n | Restore the session for this directory |
| `<leader>ql` | n | Restore the last session |
| `<leader>qd` | n | Do not save this session |
| `<leader>ha` | n | Harpoon: add current file |
| `<leader>hh` | n | Harpoon: menu |
| `<leader>1` … `<leader>4` | n | Harpoon: jump to file 1 to 4 |
| `<leader>mp` | n | Markdown preview in the browser (markdown files only) |

### Insert mode

| Keys | Action |
|---|---|
| `<CR>` | Accept the completion item |
| `<C-n>` / `<C-p>` | Next / previous completion item |
| `<C-l>` | Accept Copilot suggestion |
| `<M-l>` | Accept one word |
| `<M-S-l>` | Accept one line |
| `<M-]>` / `<M-[>` | Next / previous suggestion |
| `<C-]>` | Dismiss suggestion |
| `<C-k>` | Signature help |

### Snippets

Type the prefix and accept the completion item (`<CR>`); `<Tab>` / `<S-Tab>` jump between placeholders.

| Prefix | Inserts |
|---|---|
| `rfce`, `rafce`, `rfc`, `useState`, `useEffect` ... | React components and hooks (friendly-snippets) |
| `expapp` | Express server |
| `exrouter` | Express router with CRUD routes |
| `excontroller` | Async handler that forwards errors |
| `exmiddleware`, `exerror` | Middleware and error handler |
| `mmodel` | Mongoose schema and model |
| `mconnect` | Mongoose connection |
| `zschema` | Zod schema with inferred type |
| `usequery`, `usemutation` | TanStack Query |
| `fetchtc` | `fetch` with error handling |
| `hook` | Custom React hook |

Your own snippets live in `snippets/mern.json`.

`gc` / `gcc` comments code and uses the right syntax inside JSX (`{/* ... */}`). Tailwind class completion also works inside `cn()`, `cva()`, `clsx()`, `cx()` and `twMerge()`.

### Commands

| Command | Action |
|---|---|
| `:ToggleFormatter` | Toggle format-on-save for the current buffer |
| `:GitLink` | Copy a GitHub URL for the current line or selection |
| `:Mason` | Manage language servers and formatters |
| `:checkhealth` | Diagnose the setup |

On save, ESLint auto-fixes run first (when an ESLint config exists), then the formatter: `oxfmt` (only in projects with an oxfmt config), then `prettierd`, then `prettier`.

---

## Plugins

| Area | Plugins |
|---|---|
| Look | solarized-osaka, mini.icons, lualine, incline, tiny-cmdline, tiny-inline-diagnostic, snacks (notifier, indent, words, statuscolumn) |
| Navigation | snacks picker, oil, flash, harpoon, persistence |
| Syntax | nvim-treesitter, treesitter-textobjects, treesitter-context, ts-autotag, todo-comments, nvim-highlight-colors |
| LSP and completion | nvim-lspconfig, mason, mason-tool-installer, blink.cmp, SchemaStore, ts-error-translator |
| Editing | mini.pairs, mini.surround, ts-comments, friendly-snippets, conform |
| Git | gitsigns, mini.diff, codediff, lazygit (via snacks), gitlinker |
| Debug and test | nvim-dap, nvim-dap-ui, nvim-dap-virtual-text, neotest (vitest, jest) |
| Tools | kulala (HTTP), package-info, markdown-preview, grug-far (project replace), octo (GitHub PRs) |
| AI | copilot.lua, claudecode.nvim |
| Help | which-key |

Plugins are managed by `vim.pack` and pinned in `nvim-pack-lock.json`. Update them with `:lua vim.pack.update()`.

## Language servers and formatters

Installed automatically by Mason on start (never auto-updated):

- **Servers:** lua-language-server, vtsls, eslint-lsp, oxlint, tailwindcss-language-server, css-lsp, html-lsp, json-lsp, yaml-language-server, emmet-language-server, dockerfile-language-server, docker-compose-language-service, rust-analyzer, copilot-language-server
- **Formatters and linters:** prettier, prettierd, oxfmt, stylua, shfmt, selene, shellcheck
- **Debugger:** js-debug-adapter

## Layout

```
init.lua                      entry point
after/lsp/                    per-server settings (vtsls, jsonls, yamlls, tailwindcss, ...)
after/queries/                custom Treesitter queries (JSX text objects)
snippets/                     own Express / Mongoose / React snippets
lua/craftzdog/
  config/                     options, keymaps, autocmds, commands
  plugins/
    init.lua                  plugin list (vim.pack.add) and load order
    ui.lua  editor.lua  lsp.lua  treesitter.lua  util.lua  dev.lua
    keymaps.lua               every plugin-dependent keymap
  utils/                      helpers (editor, tabline, lualine, lazygit, icons)
stylua.toml                   formatting rules for the Lua code
```

Plugin setup lives in the group files; their keymaps live in `plugins/keymaps.lua`.
