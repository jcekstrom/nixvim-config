# All configuration related to styling
{ pkgs, ... }:
{
  extraPackages = with pkgs; [ jetbrains-mono ];

  colorschemes.tokyonight = {
    enable = true;
    settings = {
      style = "night";
      transparent = true;
    };
  };

  plugins = {
    web-devicons.enable = true;
    snacks = {
      enable = true;
      settings = {
        # TODO: dim keybinds
        dim = {
          enabled = true;
        };
        indent = {
          enabled = true;
          priority = 1;
          char = "|";
          only_scope = false;
          only_current = false;
          hl = "SnacksIndent";
        };
        # TODO: zen keybinds
        zen = {
          enabled = true;
        };
      };
    };

    rainbow-delimiters.enable = true;

    twilight = {
      enable = true;
    };

    notify = {
      enable = true;
      settings.timeout = 5000;
    };

    lualine = {
      enable = true;
      settings = {
        options = {
          icons_enabled = true;
          theme = "onedark";
          globalstatus = true;
        };
        sections = {
          lualine_x = [
            {
              __unkeyed-1.__raw = # lua
                ''
                  function()
                    local mode = vim.fn.mode()
                    if mode == "n" then
                      return "<Space> for Keymaps"
                    elseif mode == "i" or mode == "c" or mode == "R" or mode == "v" or mode == "V" or mode == "\22" then
                      return "<Ctrl /> for Keymaps"
                    else
                      return ""
                    end
                  end
                '';
              color = {
                fg = "#7aa2f7";
              };
            }
            {
              __unkeyed-1.__raw = "require('noice').api.statusline.mode.get";
              cond.__raw = "require('noice').api.statusline.mode.has";
              color = {
                fg = "#ff9e64";
              };
            }
          ];
        };
      };
    };

    noice = {
      enable = true;
      settings = {
        lsp = {
          override = {
            "vim.lsp.util.convert_input_to_markdown_lines" = true;
            "vim.lsp.util.stylize_markdown" = true;
          };
        };
        presets = {
          bottom_search = true;
        };
        cmdline.format = {
          cmdline = {
            icon = ">";
          };
          search_down = {
            icon = "🔍⌄";
          };
          search_up = {
            icon = "🔍⌃";
          };
          filter = {
            icon = "$";
          };
          lua = {
            icon = "☾";
          };
          help = {
            icon = "?";
          };
        };
        format = {
          level = {
            icons = {
              error = "✖";
              warn = "▼";
              info = "●";
            };
          };
        };
        popupmenu = {
          enabled = true;
          kindIcons = true;
        };
        extraOptions = {
          inc_rename.cmdline.format.IncRename = {
            icon = "⟳";
          };
        };
      };
      luaConfig.post = # lua
        ''
          local dismiss_noice = function()
          	require("noice").cmd("dismiss")
          end

          local noice_paused = false
          local toggle_noice = function()
          	if noice_paused then
          		vim.notify("Resuming Noice notifications")
          		require("noice").enable()
          		noice_paused = false
          		vim.notify("Noice resumed")
          	else
          		print("Pausing Noice notifications")
          		require("noice").cmd("dismiss")
          		noice_paused = true
          		vim.notify("Noice paused")
          	end
          end

          local redisplay_last_noice = function()
          	vim.cmd("Noice last")
          end

          if wk_available then
          	wk.add({
          		{ "<leader>e", group = "event notifications", icon = "󰍢 " },
          		{
          			"<leader>ed",
          			dismiss_noice,
          			desc = "dismiss notification",
          			icon = "🔕",
          			mode = { "n", "v", "o" },
          		},
          		{
          			"<leader>eh",
          			"<cmd>NoiceHistory<CR>",
          			desc = "notification history",
          			icon = "󰋚 ",
          			mode = { "n", "v", "o" },
          		},
          		{
          			"<leader>em",
          			"<cmd>messages<CR>",
          			desc = "messages",
          			icon = "󰵅 ",
          			mode = { "n", "v", "o" },
          		},
          		{
          			"<leader>et",
          			toggle_noice,
          			desc = "toggle notifications",
          			icon = "󰔡 ",
          			mode = "n",
          		},
          		{
          			"<leader>er",
          			redisplay_last_noice,
          			desc = "re-display previous notification",
          			icon = "🔔",
          			mode = { "n", "v", "o" },
          		},
          	})
          end
        '';
    };
  };
}
