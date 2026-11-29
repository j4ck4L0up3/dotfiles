return {
	"mfussenegger/nvim-jdtls",
	ft = "java",
	dependencies = { "hrsh7th/cmp-nvim-lsp", "mfussenegger/nvim-dap" },
	config = function()
		local jdtls = require("jdtls")
		local data = vim.fn.stdpath("data")
		local pkgs = data .. "/mason/packages"

		local function bundles()
			local b = {}
			vim.list_extend(
				b,
				vim.fn.glob(
					pkgs .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
					true,
					true
				)
			)
			for _, jar in ipairs(vim.fn.glob(pkgs .. "/java-test/extension/server/*.jar", true, true)) do
				local name = vim.fs.basename(jar)
				if name ~= "com.microsoft.java.test.runner-jar-with-dependencies.jar" and name ~= "jacocoagent.jar" then
					table.insert(b, jar)
				end
			end
			return b
		end

		local function on_attach(_, bufnr)
			jdtls.setup_dap({ hotcodereplace = "auto" })
			require("jdtls.dap").setup_dap_main_class_configs()

			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
			end
			map("n", "<leader>jo", jdtls.organize_imports, "Java organize imports")
			map("n", "<leader>jv", jdtls.extract_variable, "Java extract variable")
			map("v", "<leader>jv", function()
				jdtls.extract_variable(true)
			end, "Java extract variable")
			map("n", "<leader>jc", jdtls.extract_constant, "Java extract constant")
			map("v", "<leader>jc", function()
				jdtls.extract_constant(true)
			end, "Java extract constant")
			map("v", "<leader>jm", function()
				jdtls.extract_method(true)
			end, "Java extract method")
			map("n", "<leader>jt", jdtls.test_class, "Java test class")
			map("n", "<leader>jT", jdtls.test_nearest_method, "Java test nearest method")
		end

		local function start()
			local root = vim.fs.root(0, { "mvnw", "gradlew", "pom.xml", "build.gradle", "build.gradle.kts", ".git" })
				or vim.fs.dirname(vim.api.nvim_buf_get_name(0))
			local workspace = vim.fn.stdpath("cache") .. "/jdtls/workspace/" .. vim.fn.sha256(root):sub(1, 12)

			-- NOTE: add gradle wrapper checksums here
			local trusted_wrappers = {
				"621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8",
			}
			local checksums = vim.tbl_map(function(h)
				return { sha256 = h, allowed = true }
			end, trusted_wrappers)

			local java_settings = {
				signatureHelp = { enabled = true },
				contentProvider = { preferred = "fernflower" },
				imports = {
					gradle = {
						wrapper = {
							checksums = checksums,
						},
					},
				},
			}

			jdtls.start_or_attach({
				cmd = { data .. "/mason/bin/jdtls", "-data", workspace },
				root_dir = root,
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
				init_options = { bundles = bundles(), settings = { java = java_settings } },
				on_attach = on_attach,
				settings = { java = java_settings },
			})
		end

		vim.api.nvim_create_autocmd("FileType", { pattern = "java", callback = start })
		start() -- idempotent; covers buffer that triggered lazy load
	end,
}
