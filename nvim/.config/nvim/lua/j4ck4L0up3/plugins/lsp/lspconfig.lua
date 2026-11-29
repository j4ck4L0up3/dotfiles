return {
	"neovim/nvim-lspconfig",
	ft = {
		"c",
		"cpp",
		"python",
		"go",
		"rust",
		"lua",
		"ruby",
		"javascript",
		"typescript",
		"java",
		"sql",
	},
	dependencies = {
		"hrsh7th/cmp-nvim-lsp",
		{ "antosha417/nvim-lsp-file-operations", config = true },
		{ "folke/neodev.nvim", opts = {} },
	},
	config = function()
		local lspconfig = vim.lsp.config
		local enable = vim.lsp.enable
		local mason = require("mason")
		local cmp_nvim_lsp = require("cmp_nvim_lsp")

		local keymap = vim.keymap

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("UserLspConfig", {}),
			callback = function(ev)
				-- buffer local mappings
				-- see :help vim.lsp.*` for documentation on functions below
				local opts = { buffer = ev.buf, silent = true }

				-- set keybinds
				opts.desc = "Show LSP references"
				keymap.set("n", "gR", "<cmd>Telescope lsp_references<CR>", opts)

				opts.desc = "Go to declaration"
				keymap.set("n", "gD", vim.lsp.buf.declaration, opts)

				opts.desc = "Show LSP definitions"
				keymap.set("n", "gd", "<cmd>Telescope lsp_definitions<CR>", opts)

				opts.desc = "Show LSP implementations"
				keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts)

				opts.desc = "Show LSP type definitions"
				keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts)

				opts.desc = "See available code actions"
				keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)

				opts.desc = "Smart rename"
				keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)

				opts.desc = "Show buffer diagnostics"
				keymap.set("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", opts)

				opts.desc = "Show line diagnostics"
				keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)

				opts.desc = "Go to previous diagnostic"
				keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)

				opts.desc = "Go to next diagnostic"
				keymap.set("n", "]d", vim.diagnostic.goto_next, opts)

				opts.desc = "Show documentation for what is under the cursor"
				keymap.set("n", "<leader>ds", vim.lsp.buf.hover, opts)

				opts.desc = "Restart LSP"
				keymap.set("n", "<leader>rs", function()
					for _, client in ipairs(vim.lsp.get_clients()) do
						client:stop()
					end
					vim.cmd("edit")
				end, opts)

				local client = vim.lsp.get_client_by_id(ev.data.client_id)
				if client and client.name == "clangd" then
					keymap.set(
						"n",
						"<leader>ch",
						"<cmd>LspClangdSwitchSourceHeader<CR>",
						{ buffer = ev.buf, desc = "Switch source/header" }
					)
				end
			end,
		})

		-- enable autocompletion by assigning to every lsp server config
		local capabilities = vim.tbl_deep_extend(
			"force",
			{},
			vim.lsp.protocol.make_client_capabilities(),
			cmp_nvim_lsp.default_capabilities()
		)

		-- change the diagnostic symbols in the sign column (gutter)
		local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
		for type, icon in pairs(signs) do
			local hl = "DiagnosticSign" .. type
			vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
		end

		lspconfig("clangd", {
			capabilities = capabilities,
			cmd = {
				"clangd",
				"--background-index",
				"--clang-tidy",
				"--header-insertion=iwyu",
				"--completion-style=detailed",
				"-j=4",
				"--query-driver=/usr/bin/gcc*,/usr/bin/g++*,/usr/bin/c++,/usr/bin/cc",
				"--fallback-style=Google",
			},
		})
		enable("clangd")

		lspconfig("gopls", {
			capabilities = capabilities,
			cmd = { "gopls" },
			filetypes = { "go" },
			root_markers = { "go.mod", "go.sum" },
		})
		enable("gopls")

		lspconfig("rust_analyzer", {
			capabilities = capabilities,
			settings = {
				["rust_analyzer"] = {
					formatting = {
						command = { "rustfmt" },
					},
				},
			},
		})
		enable("rust_analyzer")

		lspconfig("lua_ls", {
			capabilities = capabilities,
			settings = {
				Lua = {
					runtime = {
						version = "LuaJIT",
					},
					diagnostics = {
						globals = {
							"vim",
							"require",
						},
					},
				},
			},
		})
		enable("lua_ls")

		lspconfig("eslint", {
			capabilities = capabilities,
			settings = {
				workingDirectory = { mode = "auto" },
			},
		})
		enable("eslint")

		vim.api.nvim_create_autocmd("FileType", {
			pattern = "gdscript",
			callback = function()
				vim.opt_local.expandtab = true
				vim.opt_local.shiftwidth = 2
				vim.opt_local.tabstop = 2
				vim.opt_local.softtabstop = 2
			end,
		})
		enable("gdscript")

		enable("jdtls", false)

		mason.setup()
	end,
}
