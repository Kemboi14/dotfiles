-- Nix: nixd and nixfmt come from Home Manager (~/.config/home-manager), not Mason.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nixd = {
          mason = false,
          settings = {
            nixd = {
              nixpkgs = { expr = "import (builtins.getFlake \"nixpkgs\") { }" },
              options = {
                home_manager = {
                  expr = '(builtins.getFlake "' .. vim.env.HOME .. '/.config/home-manager").homeConfigurations.nick.options',
                },
              },
            },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { nix = { "nixfmt" } } },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "nix" } },
  },
}
