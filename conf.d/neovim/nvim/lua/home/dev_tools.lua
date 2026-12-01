-- Formatters (conform) and linters (nvim-lint) by filetype. The tools are global
-- (conf.d/packages/mise.toml); :checkhealth home reports any that are missing.
local M = {
	formatters = {
		bash = { "shfmt" },
		css = { "prettier" },
		html = { "prettier" },
		javascript = { "prettier" },
		javascriptreact = { "prettier" },
		json = { "prettier" },
		lua = { "stylua" },
		markdown = { "prettier" },
		nix = { "nixfmt" },
		python = { "ruff_format" },
		sh = { "shfmt" },
		toml = { "taplo" },
		typescript = { "prettier" },
		typescriptreact = { "prettier" },
		yaml = { "prettier" },
	},
	linters = {
		bash = { "shellcheck" },
		nix = { "statix", "deadnix" },
		sh = { "shellcheck" },
		yaml = { "yamllint" },
	},
}

-- The Nix tools come with Nix (conf.d/nix); without it, .nix files get no formatter or linter.
if vim.fn.executable("nix") == 0 then
	M.formatters.nix = nil
	M.linters.nix = nil
end

return M
