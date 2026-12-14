-- Point markdownlint-cli2 at the rules kept alongside this config.
--
-- LazyVim's `lang.markdown` extra wires markdownlint-cli2 through nvim-lint, which runs it over
-- stdin as `markdownlint-cli2 -`. With no config file in scope it falls back to stock defaults,
-- and MD013 caps lines at 80 — every prose file wrapped wider than that lights up.
--
-- markdownlint-cli2 normally discovers config by walking up from the file being linted, which
-- cannot work here: stdin has no directory. So the config is passed explicitly instead.
return {
  "mfussenegger/nvim-lint",
  opts = function()
    local config = vim.fn.stdpath("config") .. "/.markdownlint.yaml"
    local linter = require("lint").linters["markdownlint-cli2"]

    if linter then
      linter.args = { "--config", config, "-" }
    end
  end,
}
