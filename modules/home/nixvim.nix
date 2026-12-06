{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.nixvim.homeModules.nixvim];

  programs.nixvim = {
    enable = true;
    # nixvim follows our nixpkgs input (see flake.nix); say so explicitly.
    nixpkgs.source = inputs.nixpkgs;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    waylandSupport = true;
    colorschemes.gruvbox.enable = true;

    plugins = {
      lualine.enable = true;

      neo-tree = {
        enable = true;
        settings.filesystem.filtered_items = {
          visible = true;
          hide_dotfiles = false;
          hide_hidden = false;
        };
      };

      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };

        grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
          bash
          c
          go
          gomod
          gosum
          json
          lua
          markdown
          markdown_inline
          nix
          rust
          sql
          toml
          yaml
        ];
      };

      lsp = {
        enable = true;
        servers = {
          # rust-analyzer is managed by rustaceanvim below.
          rust_analyzer.enable = false;

          gopls = {
            enable = true;
            settings = {
              analyses = {
                unusedparams = true;
                shadow = true;
              };
              staticcheck = true;
              gofumpt = true;
            };
          };

          nil_ls = {
            enable = true;
            settings.nix = {
              flake.autoArchive = false;
              maxMemoryMB = 512;
            };
          };

          lua_ls = {
            enable = true;
            settings.Lua = {
              diagnostics.globals = ["vim"];
              workspace.checkThirdParty = false;
            };
          };

          bashls.enable = true;
          taplo.enable = true;
        };
      };

      rustaceanvim = {
        enable = true;
        settings.server.default_settings.rust-analyzer = {
          cargo.allFeatures = true;
          checkOnSave = true;
          check.command = "clippy";
        };
      };

      nvim-autopairs = {
        enable = true;
        settings.check_ts = true;
      };
    };
  };
}
