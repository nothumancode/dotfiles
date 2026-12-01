-- Plugins, installed by Neovim's built-in manager (vim.pack) on first start.
-- nvim-pack-lock.json, next to init.lua, pins every revision: commit it with the config.
--   :lua vim.pack.update()   review and apply updates (:write confirms, :quit discards)
--   mise run nvim:sync       install plugins and tree-sitter parsers without opening Neovim
local M = {}

local function gh(repo)
	return "https://github.com/" .. repo
end

-- Tree-sitter parsers, compiled once by nvim-treesitter with the `tree-sitter` CLI and a
-- C compiler (conf.d/neovim/mise.toml, conf.d/packages/mise.toml).
M.parsers = {
	"bash",
	"css",
	"diff",
	"dockerfile",
	"git_config",
	"git_rebase",
	"gitcommit",
	"gitignore",
	"go",
	"gomod",
	"gosum",
	"html",
	"javascript",
	"jsdoc",
	"json",
	"lua",
	"luadoc",
	"make",
	"markdown",
	"markdown_inline",
	"nix",
	"python",
	"query",
	"regex",
	"rust",
	"sql",
	"toml",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"xml",
	"yaml",
}

function M.setup()
	vim.pack.add({
		-- Tagged releases ship the prebuilt fuzzy matcher, so no Rust toolchain is needed.
		{ src = gh("saghen/blink.cmp"), version = vim.version.range("1") },
		gh("rafamadriz/friendly-snippets"),
		gh("stevearc/conform.nvim"),
		gh("nvim-mini/mini.nvim"),
		gh("mfussenegger/nvim-lint"),
		gh("neovim/nvim-lspconfig"),
		{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
		gh("nvim-treesitter/nvim-treesitter-context"),
		-- Queries for mini.ai's function/class/block text objects.
		{ src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
		gh("b0o/SchemaStore.nvim"),
		gh("folke/which-key.nvim"),
	}, { confirm = false })
end

-- `tree-sitter build` compiles with -Wall. GCC 15's uninitialized-variable analysis then needs
-- more than 4 GB for one parser (gitcommit) and the kernel kills the compiler on a small
-- machine; without the analysis the same build takes 0.5 GB.
local parser_cflags = "-Wno-uninitialized -Wno-maybe-uninitialized"
local installing

-- Install missing parsers. Returns the nvim-treesitter task, which callers may wait on.
function M.install_parsers()
	if installing then
		return installing
	end
	-- Set only while the parsers build: terminals and other programs started from Neovim
	-- keep the usual environment.
	local cflags = vim.env.CFLAGS
	vim.env.CFLAGS = cflags and (cflags .. " " .. parser_cflags) or parser_cflags
	local task = require("nvim-treesitter").install(M.parsers)
	installing = task
	task:await(vim.schedule_wrap(function()
		vim.env.CFLAGS = cflags
		installing = nil
	end))
	return task
end

local function missing_parsers()
	local installed = require("nvim-treesitter").get_installed("parsers")
	return vim.tbl_filter(function(name)
		return not vim.list_contains(installed, name)
	end, M.parsers)
end

-- `mise doctor project`: exit non-zero when a parser is missing, without installing anything.
function M.check()
	local missing = missing_parsers()
	if #missing > 0 then
		io.stderr:write("missing tree-sitter parsers: " .. table.concat(missing, ", ") .. "\n")
		vim.cmd("cquit")
	end
end

-- `mise run nvim:sync`: install everything and wait; exit non-zero when a parser is missing.
function M.sync()
	M.install_parsers():wait(600000)
	local missing = missing_parsers()
	if #missing > 0 then
		io.stderr:write("\nmissing tree-sitter parsers: " .. table.concat(missing, ", ") .. "\n")
		io.stderr:write("they need `tree-sitter`, `curl`, `tar` and a C compiler (`mise bootstrap`)\n")
		vim.cmd("cquit")
	end
	print(("%d plugins, %d parsers"):format(#vim.pack.get(), #M.parsers))
end

return M
