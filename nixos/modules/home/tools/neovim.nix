{ config, lib, pkgs, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.neovim) {
    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      plugins = with pkgs.vimPlugins; [
        vim-tmux-navigator
        plenary-nvim
        telescope-nvim
        nui-nvim
        nvim-web-devicons
        neo-tree-nvim
        gitsigns-nvim
        indent-blankline-nvim
        lualine-nvim
        toggleterm-nvim
        nvim-treesitter.withAllGrammars
        nvim-lspconfig
        nvim-cmp
        cmp-nvim-lsp
        cmp-buffer
        cmp-path
        luasnip
        cmp_luasnip
        conform-nvim
      ];
      extraPackages = with pkgs; [
        gopls
        pyright
        nixd
        bash-language-server
        yaml-language-server
        terraform-ls
        nixpkgs-fmt
        shfmt
        stylua
        prettier
      ];
      initLua = ''
        ${builtins.readFile ./nvim/options.lua}
        ${builtins.readFile ./nvim/keymaps.lua}
        ${builtins.readFile ./nvim/plugins.lua}
        ${builtins.readFile ./nvim/lsp.lua}
        ${builtins.readFile ./nvim/cmp.lua}
        ${builtins.readFile ./nvim/format.lua}
      '';
    };
  };
}
