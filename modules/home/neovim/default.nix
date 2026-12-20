{ pkgs, ... }:

{
  home.packages = with pkgs; [
    neovim

    tree-sitter

    # Languages
    jdk
    jdt-language-server # Java Language Server

    # LSPs & Formatters
    # Everything referenced by lua/plugins/conform.lua and lua/plugins/lsp.lua
    # comes from here rather than Mason, so the two lists must stay in sync.
    stylua # Lua
    black # Python
    shfmt # Shell / Bash
    nixpkgs-fmt # Nix
    google-java-format # Java
    prettierd # Web (JS/TS, JSON, YAML, CSS, HTML)
    lua-language-server
    nixd # Nix LSP, with NixOS/Home Manager option completion

    # Backs clipboard = unnamedplus in lua/config/options.lua; without it every
    # yank silently stays inside neovim.
    wl-clipboard

    # Backs snacks.nvim's image module (lua/plugins/snacks.lua), which shells
    # out to `magick` to convert anything that is not a PNG before drawing it.
    # It is currently only on PATH as another package's transitive dependency.
    imagemagick
    # ImageMagick hands PDFs to `gs`; without it opening a .pdf in neovim
    # fails with "FailedToExecuteCommand 'gs'" instead of showing the page.
    ghostscript
    # `pdfinfo`, which gives the PDF viewer (lua/config/pdf.lua) page counts
    # and page sizes.
    poppler-utils

    # Search & Build utilities
    ripgrep
    fd
    gcc
    gnumake
  ];

  harmonix.configLinks."nvim" = "neovim";
}
