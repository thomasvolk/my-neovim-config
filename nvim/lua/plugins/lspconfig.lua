return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "mfussenegger/nvim-jdtls"
  },
  config = function()
    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)
    -- Capabilities required for the visualstudio lsps (css, html, etc)
    capabilities.textDocument.completion.completionItem.snippetSupport = true

    require('mason').setup({})
    local mason_lspconfig = require('mason-lspconfig')
    mason_lspconfig.setup {
        ensure_installed = { "pylsp" },
        lua_ls = function()
          vim.lsp.config.lua_ls.setup({})
        end
    }

    -- shortcuts
    vim.keymap.set('n', '<leader>r', function() vim.lsp.buf.rename() end, {noremap = true})

    -- python-lsp
    -- check if the project directory includes a pylintrc file
    local cwd = vim.fn.getcwd()
    local pylintrc = vim.fn.glob(cwd .. "/.pylintrc")
    local has_pylintrc = pylintrc ~= ""
    local args = {}

    if has_pylintrc then
      vim.notify("Using pylintrc file: " .. pylintrc)
      args = { "--rcfile", pylintrc }
    end

    vim.lsp.config('pylsp', {
      settings = {
        pylsp = {
          plugins = {
            pylint = {
              args = args,
              enabled = true,
            },
            pycodestyle = { enabled = false }, -- Disable other linters if needed
            pyflakes = { enabled = false }, -- pylint covers this; pyflakes can't ignore wildcard-import per-rule
          },
        },
      },
    })
    vim.lsp.enable("pylsp")

    -- java-lsp

    vim.lsp.config('jdtls', {
      cmd = { "jdtls" },
      filetypes = { "java" },
      root_markers = {".git", "mvnw", "gradlew", "pom.xml", "build.gradle"},
      capabilities = capabilities,
    })
    vim.lsp.enable("jdtls")

    -- ocaml-lsp

    vim.lsp.config('ocamllsp', {
      cmd = { "ocamllsp" },
      filetypes = { "ocaml", "ocaml.menhir", "ocaml.interface", "ocaml.ocamllex", "opam", "reason", "dune" },
      root_markers = {"*.opam", "esy.json", "package.json", ".git", "dune-project", "dune-workspace"},
      capabilities = capabilities
    })
    vim.lsp.enable("ocamllsp")

    -- terraform-lsp

    vim.lsp.config('terraformls', {})
    vim.lsp.enable("terraformls")


    -- lua lsp

    vim.lsp.config('lua_ls', {
      settings = {
        Lua = {
          diagnostics = {
            -- Get the language server to recognize the `vim` global
            globals = {'vim'},
          },
        },
      },
    })
    vim.lsp.enable("lua_ls")

    -- elm

    vim.lsp.config('elmls',  {
		  cmd = { "elm-language-server" },
		  filetypes = { "elm" },
		  init_options = {
			  elmAnalyseTrigger = "change",
			  elmFormatPath = "elm-format",
			  elmPath = "elm",
			  elmTestPath = "elm-test"
		  },
      root_markers = {"elm.json"}
	  })
    vim.lsp.enable("elmls")

    -- html

    vim.lsp.config('html', {
      capabilities = capabilities,
      filetypes = { "html", "templ", "xhtml" },
    })
    vim.lsp.enable("html")

    -- css

    vim.lsp.config('tailwindcss', {})
    vim.lsp.enable("tailwindcss")

    -- bash

    vim.lsp.config('bashls', {})
    vim.lsp.enable("bashls")

    -- make

    vim.lsp.config('cmake', {})
    vim.lsp.enable("cmake")

    -- rust

    vim.lsp.config('rust_analyzer', {
      filetypes = { "rust" },
      root_markers = { "Cargo.toml", "Cargo.lock", ".git" },
      capabilities = capabilities,
    })
    vim.lsp.enable("rust_analyzer")

    -- javascript / typescript
    -- TypeScript >= 7 (native port) ships no tsserver.js, so typescript-language-server
    -- cannot use it. Those projects use the built-in `tsc --lsp --stdio` instead.
    local ts_filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }
    local ts_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" }

    -- returns the project root and the major version of its local typescript (nil if none)
    local function ts_project(bufnr)
      local root = vim.fs.root(bufnr, ts_markers)
      if not root then return nil, nil end
      local pkg = vim.fs.find("node_modules/typescript/package.json", { path = root, upward = true })[1]
      if not pkg then return root, nil end
      local ok, json = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg), "\n"))
      return root, ok and tonumber((json.version or ""):match("^(%d+)")) or nil
    end

    vim.lsp.config('ts_ls', {
      capabilities = capabilities,
      filetypes = ts_filetypes,
      root_dir = function(bufnr, on_dir)
        local root, major = ts_project(bufnr)
        if root and (major or 0) < 7 then on_dir(root) end
      end,
    })
    vim.lsp.enable("ts_ls")

    vim.lsp.config('tsc_native', {
      capabilities = capabilities,
      cmd = function(dispatchers, config)
        local tsc = vim.fs.joinpath(config.root_dir, "node_modules", ".bin", "tsc")
        return vim.lsp.rpc.start({ tsc, "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
      end,
      filetypes = ts_filetypes,
      root_dir = function(bufnr, on_dir)
        local root, major = ts_project(bufnr)
        if root and (major or 0) >= 7 then on_dir(root) end
      end,
    })
    vim.lsp.enable("tsc_native")

  end
}
