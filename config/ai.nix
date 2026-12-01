# All configuration related to AI coding-agent integrations
{
  config,
  lib,
  pkgs,
  ...
}:
let
  code-preview-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "code-preview.nvim";
    version = "2.3.0";

    src = pkgs.fetchFromGitHub {
      owner = "Cannon07";
      repo = "code-preview.nvim";
      tag = "v2.3.0";
      hash = "sha256-V/V6gYexosGWa2vt6cd0Gg1RZNEMRZvFLgsoQNnKzbk=";
    };

    # Ensure hook shims and Lua workers are executable inside the read-only Nix store
    postInstall = ''
      chmod +x $out/bin/*.sh $out/bin/*.lua
    '';

    meta = {
      description = "Review AI coding-agent edits as native Neovim diffs before disk write";
      homepage = "https://github.com/Cannon07/code-preview.nvim";
      license = pkgs.lib.licenses.mit;
    };
  };
in
{
  # Hook shims require jq (parsing.nix already includes jq when nix support is enabled)
  extraPackages = lib.optionals (!config.language_support.nix.enable) [
    pkgs.jq
  ];

  extraPlugins = [
    code-preview-nvim
  ];

  # Recommended companion settings so buffers auto-reload after an accepted agent edit
  opts.autoread = true;

  autoCmd = [
    {
      event = [
        "FocusGained"
        "BufEnter"
        "CursorHold"
      ];
      command = "checktime";
    }
  ];

  extraConfigLuaPost = # lua
    ''
      require("code-preview").setup({
        diff = {
          layout = "inline", -- "inline" | "tab" | "vsplit"
        },
      })

      if wk_available then
        wk.add({
          { "<leader>dq", icon = "󰅖 ", desc = "close code-preview diff" },
        })
      end
    '';
}
