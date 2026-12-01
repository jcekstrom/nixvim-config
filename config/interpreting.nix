# All configuration related to LSPs
{
  lib,
  config,
  pkgs,
  ...
}:
let
  ls = config.language_support;
  inherit (lib) mkIf;
in
{
  # Toolchain packages not automatically provided by lsp.servers.*
  extraPackages = with pkgs; [
    cargo
    go
    rustc
    typescript
    zig
  ];

  extraPlugins = with pkgs.vimPlugins; [
    webapi-vim
  ];

  diagnostic.settings = {
    virtual_lines = false;  # Explicitly disable virtual lines
    virtual_text = {
      severity_sort = true;
      source = "if_many";
    };
  };

  lsp = {
    servers = {
      "*" = {
        enable = true;
        config = {
          capabilities = {
            textDocument = {
              semanticTokens = {
                multilineTokenSupport = true;
              };
            };
          };
          root_markers = [
            ".git"
          ];
        };
      };
      # TODO: Fix this https://github.com/bergercookie/asm-lsp/issues/193
      asm_lsp = {
        enable = true;
      };
      bashls = {
        enable = true;
      };
      clangd = {
        enable = true;
      };
      cmake = {
        enable = true;
      };
      cssls = {
        enable = true;
      };
      eslint = {
        enable = true;
      };
      gopls = {
        enable = true;
      };
      jsonls = {
        enable = true;
      };
      lua_ls = mkIf ls.lua.enable {
        enable = true;
        config = {
          cmd = [
            "lua-language-server"
          ];
          filetypes = [
            "lua"
          ];
          root_markers = [
            ".git"
            "lua_ls_config.json"
            "init.lua"
          ];
          settings = {
            Lua = {
              workspace = {
                checkThirdParty = false;
              };
              telemetry = {
                enable = false;
              };
              diagnostics = {
                globals = [ "vim" ];
              };
            };
          };
        };
      };
      nixd = mkIf ls.nix.enable {
        enable = true;
        config = {
          cmd = [ "nixd" ];
          filetypes = [ "nix" ];
          root_markers = [
            "flake.nix"
            "default.nix"
            ".git"
          ];

          settings = {
            nixd = {
              nixpkgs = {
                expr = # nix
                  ''
                    import <nixpkgs> { }
                  '';
              };
              formatting = {
                command = [ "nixfmt" ];
              };
              options = {
                nixos = {
                  expr = # nix
                    ''
                      (builtins.getFlake ("git+file://" + toString ./.)).nixosConfigurations."ora".options
                    '';
                };
                home_manager = {
                  expr = # nix
                    ''
                      (builtins.getFlake ("git+file://" + toString ./.)).homeConfigurations."jce".options
                    '';
                };
              };
            };
          };
        };
      };

      pyrefly = mkIf ls.python.enable {
        enable = true;
      };

      ruff = mkIf ls.python.enable {
        enable = true;
        config = {
          filetypes = [ "python" ];
          on_attach.__raw = # lua
            ''
              function(client, _)
                -- Defer hover to pyrefly so hover info is not duplicated
                client.server_capabilities.hoverProvider = false
              end
            '';
        };
      };
      # rust-analyzer is managed by plugins.rustaceanvim below
      superhtml = {
        enable = true;
      };
      ts_ls = {
        enable = true;
      };
      yamlls = {
        enable = true;
      };
      zls = {
        enable = true;
      };
    };
  };

  plugins = {
    lspconfig.enable = true;
    rustaceanvim = {
      enable = true;
      settings.server = {
        default_settings = {
          rust-analyzer = {
            cargo = {
              buildScripts.enable = true;
              features = "all";
            };

            diagnostics = {
              enable = true;
              styleLints.enable = true;
            };

            checkOnSave = true;
            check = {
              command = "clippy";
              features = "all";
            };

            files = {
              excludeDirs = [
                ".cargo"
                ".direnv"
                ".git"
                "node_modules"
                "target"
              ];
            };

            inlayHints = {
              bindingModeHints.enable = true;
              closureStyle = "rust_analyzer";
              closureReturnTypeHints.enable = "always";
              discriminantHints.enable = "always";
              expressionAdjustmentHints.enable = "always";
              implicitDrops.enable = true;
              lifetimeElisionHints.enable = "always";
              rangeExclusiveHints.enable = true;
            };

            procMacro = {
              enable = true;
            };

            rustc.source = "discover";
          };
        };
      };
    };
    none-ls = {
      enable = true;
      sources = {
        diagnostics = {
          checkmake.enable = true;
        };
      };
    };
    lazydev.enable = true;

  };
}
