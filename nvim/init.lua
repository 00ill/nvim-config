-- Bootstrap lazy.nvim plugin manager if not installed
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Set leader key to space for convenience
vim.g.mapleader = " "

require("lazy").setup({
  -- Everforest colorscheme
  {
    "sainnhe/everforest",
    config = function()
      vim.cmd.colorscheme("everforest")
      vim.opt.termguicolors = true
    end,
  },
  -- File tree explorer
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      require("nvim-tree").setup({
        update_focused_file = { enable = true, update_root = true },
        respect_buf_cwd = true,
        hijack_directories = {
          enable = true,
          auto_open = true,
        },
        -- Detect project root with Makefile, .git, or package.json
        root_dirs = { "Makefile", ".git", "package.json" },
        -- Optional: customize view and icons here
        view = {
          width = 30,
          side = "left",
        },
      })
      -- Keymap to toggle file tree with <leader>e
      vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Toggle file tree" })
    end,
  },
  -- Treesitter for syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup {
        ensure_installed = { "c", "cpp" },
        highlight = { enable = true },
      }
    end,
  },
  {
      "folke/noice.nvim",
      dependencies = {
        "MunifTanjim/nui.nvim",
        "rcarriga/nvim-notify",
      },
      config = function()
        require("noice").setup({
          cmdline = {
            enabled = true,
            -- Enable popup UI for `:`
            view = "cmdline_popup",
            opts = {
              position = {
                row = 5,
                col = "50%",
              },
              size = {
                width = 60,
              },
            },
            format = {
              cmdline = { icon = "", lang = "vim" },
            },
          },
          -- ... additional config if needed
        })
      end,
 },


{
  "nvim-telescope/telescope.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
      local telescope = require("telescope")
      local builtin = require("telescope.builtin")
      -- 키맵 설정
      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find Files" })
      vim.keymap.set("n", "<leader>fg", function()
          builtin.live_grep({
              default_text = vim.fn.expand("<cword>"),
              glob_pattern = { "*.c", "*.h", "*.cpp" },
              attach_mappings = function(_, map)
                  vim.schedule(function()
                      vim.cmd("stopinsert")
                  end)
                  return true
              end,
          })
      end, { desc = "Live Grep with word under cursor (C/C++ only)" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find Buffers" })
      -- Remove <leader>fp if you don't use projects extension
  end,
}
,
    -- LSP configuration and plugins



{
  "neovim/nvim-lspconfig",
  config = function()
    local lspconfig = require("lspconfig")

    -- Define capabilities for completion support
    local capabilities = vim.lsp.protocol.make_client_capabilities()

    -- Define on_attach function for keymaps or other setup after LSP attaches (optional)
    local on_attach = function(client, bufnr)
      -- Example: map K to show hover documentation
      vim.api.nvim_buf_set_keymap(bufnr, "n", "K", "<cmd>lua vim.lsp.buf.hover()<CR>", { noremap=true, silent=true })
    end

    -- C/C++ LSP setup
    lspconfig.clangd.setup{
      cmd = { "clangd", "--compile-commands-dir=.", "--header-insertion=never" },
      capabilities = capabilities,
      on_attach = on_attach,
      settings = {
        clangd = {
          compilationDatabasePath = ".",
          fallbackFlags = { "-I/usr/lib/modules/6.16.7-arch1-1/build/include" },
        }
      },
      init_options = {
        compilationDatabasePath = ".",
        clangdFileStatus = true,
      }
    }

    -- Lua LSP setup
    lspconfig.lua_ls.setup({
      on_attach = on_attach,
      capabilities = capabilities,
      settings = {
        Lua = {
          format = { enable = true },
          diagnostics = {
            globals = { "vim" },
          },
        },
      },
    })
  end,
}
,

  -- LuaSnip snippet engine
  {
    "L3MON4D3/LuaSnip",
    config = function()
      require("luasnip.loaders.from_vscode").lazy_load()
    end,
  },

  -- Autocompletion framework
  {
    "hrsh7th/nvim-cmp",
    dependencies = { "hrsh7th/cmp-nvim-lsp", "hrsh7th/cmp-buffer", "hrsh7th/cmp-path", "saadparwaiz1/cmp_luasnip", "L3MON4D3/LuaSnip" },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup {
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, {"i", "s"}),

          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, {"i", "s"}),

          ["<CR>"] = cmp.mapping.confirm({ select = true }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      }
    end,
  },
})

-- Basic editor settings for coding
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.cursorline = true
vim.opt.termguicolors = true



vim.keymap.set('n', '<leader>v', ':vsplit<CR>', { desc = "Vertical Split" })
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = "Move to left window" })
vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = "Move to window below" })
vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = "Move to window above" })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = "Move to right window" })
-- Key mappings for LSP
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Hover symbol info" })
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })

vim.keymap.set("v", "<leader>y", '"+y', { desc = "Copy to system clipboard" })
vim.keymap.set("n", "<leader>y", '"+yy', { desc = "Copy current line to system clipboard" })

vim.keymap.set('n', '<leader>p', '"+p', { desc = "Paste from clipboard" })
vim.keymap.set('v', '<leader>p', '"+p', { desc = "Paste from clipboard (visual)" })

-- Format current buffer with LSP on <leader>f
vim.keymap.set('n', '<leader>f', function()
  vim.lsp.buf.format({ async = true })
end, { desc = "Format code" })

