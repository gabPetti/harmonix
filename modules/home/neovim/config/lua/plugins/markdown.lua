return {
  -- Renders markdown in the buffer itself: headings, lists, checkboxes, code
  -- blocks, tables and callouts are drawn with virtual text and concealment,
  -- and the cursor line drops back to raw source so editing stays literal.
  -- It reads the markdown/markdown_inline parsers from treesitter.lua and
  -- takes its icons from mini.icons (editor.lua).
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.nvim" },
    opts = {
      -- Raw source in insert mode too, not just on the cursor line, matching
      -- how inline images are hidden while inserting (images.lua).
      render_modes = { "n", "c", "t" },
      -- Rendering LaTeX needs latex2text/utftex on PATH, which nothing here
      -- installs; left on, it warns on every buffer that contains math.
      latex = { enabled = false },
      code = {
        -- The language icon and name go in the block's top border, so the
        -- fence line doesn't render as an empty bar.
        border = "thin",
      },
    },
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle markdown rendering" },
    },
  },
}
